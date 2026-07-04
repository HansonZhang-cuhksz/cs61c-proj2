.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
#   a0 (int*) is the pointer to the array
#   a1 (int)  is the # of elements in the array
# Returns:
#   None
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
# ==============================================================================
relu:
    # Prologue
    addi sp sp -12
    sw ra 0(sp)
    sw s0 4(sp)
    sw s1 8(sp)

    mv s1 a0

    bge x0 a1 invalid_n

loop_start:
    bge x0 a1 loop_end # branch to end

    lw s0 0(a0) # load current word

    # Positive a0
    bge s0, zero, loop_continue

    # Negative a0
    mv s0 x0

loop_continue:
    sw s0 0(a0) # store word

    addi a0 a0 4    # move ptr
    addi a1 a1 -1

    j loop_start


loop_end:
    # Epilogue
    mv a0 s1

    lw ra 0(sp)
    lw s0 4(sp)
    lw s1 8(sp)
    addi sp sp 12
    jr ra

invalid_n:
    li a0 36
    j exit