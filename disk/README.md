
# RISC-V Kernel

A small operating system kernel written from scratch for **RISC-V 32-bit**, developed as a learning project to understand low-level systems programming, memory management, virtual memory, privilege levels, and process execution.

The project is built and tested using **QEMU** and a RISC-V cross-compilation toolchain.

> **Status:** In development 🚧

---

## Current Progress

The kernel currently has the foundations for:

* RISC-V 32-bit boot and kernel initialization
* Custom linker scripts
* Physical page allocation
* Virtual memory and paging
* Sv32 two-level page tables
* Virtual-to-physical address mapping
* Kernel identity mapping
* User-space address layout
* User application extraction and embedding
* Initial process creation
* User application memory loading

The next major step is transitioning the CPU from **Supervisor Mode (S-mode)** into **User Mode (U-mode)** and beginning execution of the loaded application.

---

## Architecture

```text
                ┌─────────────────────┐
                │      RISC-V CPU     │
                └──────────┬──────────┘
                           │
                           ▼
                ┌─────────────────────┐
                │       Kernel        │
                │       S-mode        │
                └──────────┬──────────┘
                           │
                    Page Tables / MMU
                           │
              ┌────────────┴────────────┐
              ▼                         ▼
       Kernel Address Space       User Address Space
              │                         │
              │                         │
              ▼                         ▼
       Physical Memory            User Application
                                  0x01000000
```

---

# Memory Management

## Sv32 Paging

The kernel uses RISC-V's **Sv32 virtual memory scheme**.

A 32-bit virtual address is divided into:

```text
31                  22 21                  12 11           0
┌────────────────────┬──────────────────────┬───────────────┐
│      VPN[1]        │       VPN[0]         │ Page Offset   │
│      10 bits       │       10 bits        │    12 bits    │
└────────────────────┴──────────────────────┴───────────────┘
```

The page size is:

```text
4096 bytes = 0x1000 bytes
```

VPN indices are extracted using:

```c
uint32_t vpn1 = (vaddr >> 22) & 0x3ff;
uint32_t vpn0 = (vaddr >> 12) & 0x3ff;
```

This allows the kernel to locate the appropriate entries in the two-level page table.

---

## Page Mapping

The kernel provides a `map_page()` function for creating virtual-to-physical mappings.

Conceptually:

```text
Virtual Address
      │
      ▼
┌───────────────┐
│   Page Table  │
└───────┬───────┘
        │
        ▼
Physical Address
```

For example, a user page can be mapped as:

```text
Virtual                  Physical
0x01000000  ──────────→  0x81000000
```

The physical address does not need to match the virtual address.

---

## Kernel Identity Mapping

Kernel memory is currently identity-mapped:

```text
Virtual Address          Physical Address

0x80200000 ───────────→ 0x80200000
0x80201000 ───────────→ 0x80201000
0x80202000 ───────────→ 0x80202000
...
```

This allows the kernel to continue accessing its existing memory addresses after switching to a process's page table.

---

# User Applications

## User Virtual Address

User applications are linked to begin at:

```c
#define USER_BASE 0x1000000
```

This corresponds to the address defined in `user.ld`:

```ld
. = 0x1000000;
```

The linker script therefore establishes the virtual address at which the application expects to execute.

---

## Linker Script

The user application uses a custom GNU linker script:

```text
user.ld
```

It defines the application's memory layout:

```text
0x01000000
     │
     ▼
┌────────────────────┐
│ .text              │  Machine code
├────────────────────┤
│ .rodata            │  Read-only data
├────────────────────┤
│ .data              │  Initialized data
├────────────────────┤
│ .bss               │  Zero-initialized data
├────────────────────┤
│                    │
│ 64 KB stack space  │
│                    │
└────────────────────┘
```

The linker script also defines:

```ld
__stack_top = .;
```

which provides a symbol that can be referenced by startup code.

---

# Application Extraction

Applications are first linked into an ELF executable:

```text
shell.c
user.c
common.c
     │
     ▼
 shell.elf
```

The ELF executable is then converted into a raw binary:

```text
shell.elf
    │
    │ llvm-objcopy
    ▼
shell.bin
```

The raw binary contains the application's execution image without the ELF container information.

---

# Embedding the Application

The raw application binary is converted into an object file so it can be linked into the kernel.

The linker provides symbols representing the embedded binary:

```c
extern char _binary_shell_bin_start[];
extern char _binary_shell_bin_size[];
```

Conceptually:

```text
_kernel image
┌─────────────────────────────────────┐
│ Kernel code                         │
│ Kernel data                         │
│                                     │
│ Embedded shell.bin                  │
│ ┌─────────────────────────────────┐ │
│ │ User application image          │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

The kernel can then access the application as a block of memory.

---

# Process Creation

The `create_process()` function is responsible for constructing the initial execution environment for a user application.

A process currently consists conceptually of:

```text
Process
├── Page Table
├── User Application
├── User Stack
└── Saved CPU State
```

---

## Loading the Application

The application image is copied into newly allocated physical pages.

The kernel processes the image one page at a time:

```c
for (uint32_t off = 0; off < image_size; off += PAGE_SIZE)
```

For every page:

1. Allocate a physical page.
2. Determine how much application data remains.
3. Copy the application data into the physical page.
4. Map the physical page into the user's virtual address space.

For example:

```text
shell.bin

┌───────────────┐
│ Page 0        │ ──────────→ Physical Page A
├───────────────┤
│ Page 1        │ ──────────→ Physical Page B
├───────────────┤
│ Page 2        │ ──────────→ Physical Page C
└───────────────┘
```

These physical pages are then mapped to:

```text
Virtual Address

0x01000000 ───→ Physical Page A
0x01001000 ───→ Physical Page B
0x01002000 ───→ Physical Page C
```

The application therefore executes from the virtual addresses it was linked for.

---

# User Page Permissions

User application pages are currently mapped with:

```c
PAGE_U | PAGE_R | PAGE_W | PAGE_X
```

These flags allow user-mode code to:

* `U` — access the page from User Mode
* `R` — read the page
* `W` — write the page
* `X` — execute instructions from the page

These permissions are stored directly in the page table entries.

---

# Process Stack

A physical page is allocated for the process stack:

```c
*--sp = (uint32_t *) alloc_pages(1);
```

The process also receives an initial saved register state.

This provides the foundation for eventually switching the CPU into the process and allowing it to execute independently from the kernel.

---

# Privilege Levels

The kernel runs in a privileged RISC-V mode, while applications are intended to run in **User Mode**.

The basic architecture is:

```text
             CPU
              │
       ┌──────┴──────┐
       │             │
       ▼             ▼
    S-mode         U-mode
    Kernel         Application
       │             │
       │             │
       └──────┬──────┘
              │
           Syscalls
```

The kernel controls resources such as:

* Physical memory
* Virtual memory
* Page tables
* Processes
* CPU execution
* Hardware

User applications interact with the kernel through controlled mechanisms such as system calls.

---

# Toolchain

The project currently uses:

* **C11**
* **Clang**
* **LLVM LLD**
* **LLVM objcopy**
* **RISC-V 32-bit target**
* **QEMU**

Example compiler configuration:

```text
--target=riscv32-unknown-elf
-fuse-ld=lld
-ffreestanding
-nostdlib
-fno-stack-protector
```

The kernel is built as a freestanding program rather than a normal operating-system application.

---

# Build Environment

The project was originally using a macOS Homebrew path for LLVM tools:

```text
/opt/homebrew/opt/llvm/bin/llvm-objcopy
```

On Ubuntu, the LLVM tool is installed at:

```text
/usr/bin/llvm-objcopy
```

The build script should therefore use either:

```bash
OBJCOPY=/usr/bin/llvm-objcopy
```

or preferably:

```bash
OBJCOPY=llvm-objcopy
```

so that the script relies on the system `PATH`.

---

# Project Structure

A simplified view of the project:

```text
.
├── kernel source
├── shell.c
├── user.c
├── common.c
├── user.ld
├── run.sh
├── shell.elf
├── shell.bin
└── shell.map
```

The exact structure may evolve as more kernel components are added.

---

# Roadmap

## Completed / In Progress

* [x] RISC-V cross compilation
* [x] Kernel bootstrapping
* [x] Custom linker scripts
* [x] Physical page allocation
* [x] Sv32 page tables
* [x] Virtual-to-physical page mapping
* [x] Kernel identity mapping
* [x] User-space virtual address layout
* [x] Application ELF → raw binary conversion
* [x] Embedding user application into kernel
* [x] Initial process creation
* [x] Loading application pages into physical memory
* [x] Mapping application pages into user virtual memory
* [ ] Enter User Mode
* [ ] Set `sepc` to the user entry point
* [ ] Configure user stack
* [ ] Implement system calls
* [ ] Implement traps/exceptions
* [ ] Implement process termination
* [ ] Implement multiple processes
* [ ] Implement context switching
* [ ] Implement a scheduler
* [ ] Improve memory isolation
* [ ] Run a functional user shell

---

# Key Concepts Learned

This project has so far involved several fundamental operating-system concepts:

* CPU privilege levels
* Physical vs. virtual addresses
* Page tables
* Sv32
* VPNs and PPNs
* Page table entries
* Memory permissions
* Identity mapping
* Process address spaces
* Linker scripts
* ELF executables
* Raw binary images
* Linker-generated symbols
* C compiler attributes
* Stack initialization
* Physical page allocation
* Application loading
* Memory isolation

The goal is not simply to produce a functional kernel, but to understand **what the hardware and software are actually doing at each layer**.

---

## Current Milestone

The kernel has reached the point
