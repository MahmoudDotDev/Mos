# Mos
# RISC-V Operating System

A small operating system kernel written in C and RISC-V assembly, built from scratch while learning how operating systems work at a low level.

## About

This project follows a from-scratch OS development tutorial and is focused on understanding what happens underneath higher-level programming abstractions.

The goal is to progressively build a functioning operating system while learning about:

- RISC-V architecture
- C and assembly interaction
- Boot processes
- OpenSBI and the SBI interface
- CPU privilege levels
- Exceptions and traps
- Interrupts
- Memory management
- Virtual memory
- Processes
- System calls
- Device drivers

## Current Progress

- [x] Basic RISC-V kernel
- [x] Boot into the kernel through OpenSBI
- [x] Set up the kernel stack
- [x] Implement SBI calls
- [x] Implement `putchar()`
- [x] Implement a basic `printf()`
- [x] Kernel panic functionality
- [ ] Trap handling
- [ ] Exception handling
- [ ] Interrupt handling
- [ ] Memory management
- [ ] Processes
- [ ] Virtual memory
- [ ] System calls
- [ ] Device drivers
- [ ] User programs

## Building and Running

### Requirements

- Clang
- LLVM/Lld
- QEMU
- RISC-V target support

### Run

```bash
./run.sh
