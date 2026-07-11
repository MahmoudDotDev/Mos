lw a0, (a1) 
#Stands for load word and basically reads a word (means 32 bits, 4 bytes).
#Copies the value stored in address of a1, () are like * in C a0 = *a1; they return the value in the address.

sw a0, (a1) 
# Stands for store word  
# In C this would be: *a1 = a0;

#Basically, lw reads from memory, sw writes to memory.

bnez a0, <label> #go to label if a0 is not zero

<label>:
  #this would execute if a0 is not zero.<F49>

li a0, 123
jal ra, <label>

int func(int a) {
    a += 1;
    return a;
}

<label>:
    addi a0, a0, 1 #Increment a0 by 1 
    ret #return to the address stored in ra.
        # a0 register has the return value


addi sp, sp, -4 #Move the stack pointer down by 4 bytes (stack allocation)
sw a0, (sp) #Store a0 to the stack 

lw a0, (sp) #Load a0 from the stack 
addi sp, sp, 4 #Move the stack pointer up by 4 bytes (stack deallocaion)
