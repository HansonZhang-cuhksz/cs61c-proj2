.globl classify

.text
# =====================================
# COMMAND LINE ARGUMENTS
# =====================================
# Args:
#   a0 (int)        argc
#   a1 (char**)     argv
#   a1[1] (char*)   pointer to the filepath string of m0
#   a1[2] (char*)   pointer to the filepath string of m1
#   a1[3] (char*)   pointer to the filepath string of input matrix
#   a1[4] (char*)   pointer to the filepath string of output file
#   a2 (int)        silent mode, if this is 1, you should not print
#                   anything. Otherwise, you should print the
#                   classification and a newline.
# Returns:
#   a0 (int)        Classification
# Exceptions:
#   - If there are an incorrect number of command line args,
#     this function terminates the program with exit code 31
#   - If malloc fails, this function terminates the program with exit code 26
#
# Usage:
#   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>
classify:
    # Check arg
    li t0 5
    bne a0 t0 arg_error

    # Prologue
    addi sp sp -52
    sw ra 0(sp)
    sw s0 4(sp)
    sw s1 8(sp)
    sw s2 12(sp)
    sw s3 16(sp)
    sw s4 20(sp)
    sw s5 24(sp)
    sw s6 28(sp)    # row of m0
    sw s7 32(sp)    # col of m0
    sw s8 36(sp)    # row of m1
    sw s9 40(sp)    # col of m1
    sw s10 44(sp)   # row of input
    sw s11 48(sp)   # col of input

    # Set s registers
    mv s0 a1
    mv s1 a2        # silent mode
    lw s2 4(s0)     # filename of m0
    lw s3 8(s0)     # filename of m1
    lw s4 12(s0)    # filename of input
    lw s5 16(s0)    # filename of output

    # Read pretrained m0
    # Call read_matrix
    # Set args
    mv a0 s2
    addi sp sp -8
    addi a1 sp 0
    addi a2 sp 4
    
    jal ra read_matrix

    mv s2 a0    # s2 then become ptr of m0
    lw s6 0(sp)
    lw s7 4(sp)
    # Restore sp
    addi sp sp 8
    # End calling read_matrix

    # Read pretrained m1
    # Call read_matrix
    # Set args
    mv a0 s3
    addi sp sp -8
    addi a1 sp 0
    addi a2 sp 4
    
    jal ra read_matrix

    mv s3 a0    # s3 then become ptr of m1
    lw s8 0(sp)
    lw s9 4(sp)
    # Restore sp
    addi sp sp 8
    # End calling read_matrix


    # Read input matrix
    # Call read_matrix
    # Set args
    mv a0 s4
    addi sp sp -8
    addi a1 sp 0
    addi a2 sp 4
    
    jal ra read_matrix

    mv s4 a0    # s4 then become ptr of input
    lw s10 0(sp)
    lw s11 4(sp)
    # Restore sp
    addi sp sp 8
    # End calling read_matrix

    # Malloc heap memory for h
    # Set args
    mul a0 s6 s11
    slli a0 a0 2

    # Call malloc
    jal ra malloc
    beq a0 x0 malloc_error
    
    mv s0 a0    # s0 now become the ptr to h (Uninitialized)
    # End calling malloc

    # Compute h = matmul(m0, input)
    # Set args
    mv a0 s2
    mv a1 s6
    mv a2 s7
    mv a3 s4
    mv a4 s10
    mv a5 s11
    mv a6 s0

    # Call matmul
    jal ra matmul
    # Free m0 and input
    mv a0 s2
    jal ra free 
    mv a0 s4 
    jal ra free
    # End free
    mv s6 s6    # s6 then become row of h
    mv s7 s11   # s7 then become col of h
    # End calling matmul

    # Compute h = relu(h)
    # Set args
    mv a0 s0
    mul a1 s6 s7
    # Call relu
    jal ra relu
    # End calling relu

    # Malloc memory for output matrix
    mul a0 s8 s7
    slli a0 a0 2

    jal ra malloc
    mv s4 a0
    # End calling malloc

    # Compute o = matmul(m1, h)
    # Set args
    mv a0 s3
    mv a1 s8
    mv a2 s9
    mv a3 s0
    mv a4 s6
    mv a5 s7
    mv a6 s4

    # Call matmul
    jal ra matmul
    # Free m1 and h
    mv a0 s3
    jal ra free 
    mv a0 s0
    jal ra free 
    # End free
    mv s2 s8    # s2 then become row of output
    mv s3 s7    # s3 then become col of output
                # s4 is the address of the output matrix
    # End calling matmul
    

    # Write output matrix o
    # Set args
    mv a0 s5
    mv a1 s4    # s4 is the address of the output matrix
    mv a2 s2
    mv a3 s3

    # Calling write_matrix
    jal ra write_matrix
    # End Writing matrix

    # Compute and return argmax(o)
    # Set args
    mv a0 s4
    mul a1 s2 s3

    # Calling argmax
    jal ra argmax
    mv s5 a0   # s5 now becomes argmax(o)
    # End calling argmax

    # Free output matrix
    mv a0 s4
    jal ra free
    # End free output matrix


    # If enabled, print argmax(o) and newline
    bne s1 x0 End
    # Print argmax(o)
    mv a0 s5
    jal ra print_int
    # End Print argmax
    # Print newline char
    li a0 '\n'
    jal ra print_char
    # End Print \n

End:
    mv a0 s5

    # Epilogue
    lw ra 0(sp)
    lw s0 4(sp)
    lw s1 8(sp)
    lw s2 12(sp)
    lw s3 16(sp)
    lw s4 20(sp)
    lw s5 24(sp)
    lw s6 28(sp)    # row of m0
    lw s7 32(sp)    # col of m0
    lw s8 36(sp)    # row of m1
    lw s9 40(sp)    # col of m1
    lw s10 44(sp)   # row of input
    lw s11 48(sp)   # col of input
    addi sp sp 52

    jr ra

malloc_error:
    li a0 26
    j exit
arg_error:
    li a0 31
    j exit