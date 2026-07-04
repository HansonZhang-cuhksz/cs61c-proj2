.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
#   d = matmul(m0, m1)
# Arguments:
#   a0 (int*)  is the pointer to the start of m0
#   a1 (int)   is the # of rows (height) of m0
#   a2 (int)   is the # of columns (width) of m0
#   a3 (int*)  is the pointer to the start of m1
#   a4 (int)   is the # of rows (height) of m1
#   a5 (int)   is the # of columns (width) of m1
#   a6 (int*)  is the pointer to the the start of d
# Returns:
#   None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 38
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 38
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 38
# =======================================================
matmul:

    # Error checks
    bge x0 a1 invalid_row_or_col    # row or col < 1
    bge x0 a2 invalid_row_or_col
    bge x0 a4 invalid_row_or_col
    bge x0 a5 invalid_row_or_col

    bne a2 a4 invalid_row_or_col    # col 1 != row 2

    # Prologue
    addi sp sp -32
    sw ra 0(sp)
    sw s0 4(sp)
    sw s1 8(sp)
    sw s2 12(sp)
    sw s3 16(sp)
    sw s4 20(sp)
    sw s5 24(sp)
    sw s6 28(sp)

    mv s0 a0    # Ptr of 1
    mv s1 a1    # Row of 1
    mv s2 a2    # Col of 1
    mv s3 a3    # Ptr of 2
    mv s4 a4    # Row of 2
    mv s5 a5    # Col of 2
    mv s6 a6    # Ptr of out
    
    li t0 4
    mul t0 t0 s2    # t0 is step of mat1
    li t1 4         # t1 is step of mat2

outer_loop_start:
    bge x0 s1 outer_loop_end
     
    mv t2 s3

inner_loop_start:
    bge x0 s5 inner_loop_end
    

    # Call dot
    # Save t0, t1
    addi sp sp -28
    sw t0 0(sp)
    sw t1 4(sp)
    sw t2 8(sp)
    sw a1 12(sp)
    sw a2 16(sp)
    sw a4 20(sp)
    sw a5 24(sp)
    # Write args
    mv a0 s0 # a0 : Address of the first array
    mv a1 s3 # a1 : Address of the second array
    mv a2 a2 # a2 : The number of elements used in calculation
    li a3 1  # a3 : The stride of the first array   
    mv a4 a5 # a4 : The stride of the second array

    jal ra dot
    
    sw a0 0(s6)

    # Restore t0, t1
    
    lw t0 0(sp)
    lw t1 4(sp)
    lw t2 8(sp)
    lw a1 12(sp)
    lw a2 16(sp)
    lw a4 20(sp)
    lw a5 24(sp)
    addi sp sp 28


    # Prepare next loop
    addi s6 s6 4
    add s3 s3 t1
    addi s5 s5 -1
    j inner_loop_start

inner_loop_end:
    # Prepare next loop
    mv s3 t2
    mv s5 a5 
    add s0 s0 t0 # Move one step for First Mat
    addi s1 s1 -1

    j outer_loop_start

outer_loop_end:

    # Epilogue
    lw s6 28(sp)
    lw s5 24(sp)
    lw s4 20(sp)
    lw s3 16(sp)
    lw s2 12(sp)
    lw s1 8(sp)
    lw s0 4(sp)
    lw ra 0(sp)
    addi sp sp 32

    jr ra

invalid_row_or_col:
    addi a0 x0 38
    j exit