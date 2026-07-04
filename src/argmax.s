.globl argmax

.text
# =================================================================
# FUNCTION: Given a int array, return the index of the largest
#   element. If there are multiple, return the one
#   with the smallest index.
# Arguments:
#   a0 (int*) is the pointer to the start of the array
#   a1 (int)  is the # of elements in the array
# Returns:
#   a0 (int)  is the first index of the largest element
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
# =================================================================
argmax:
    # Prologue
    addi sp sp -16
    sw ra 0(sp)
    sw s0 4(sp)
    sw s1 8(sp)
    sw s2 12(sp)

bge zero a1 invalid_n

lw s1 0(a0)
mv s2 x0
mv t0 x0
loop_start:
    bge t0 a1 loop_end
    lw s0 0(a0)
    blt s1 s0 loop_continue

loop_update:
    addi a0 a0 4
    addi t0 t0 1
    j loop_start

loop_continue:
    mv s1 s0
    mv s2 t0
    j loop_update


loop_end:
    mv a0 s2
    # Epilogue
    lw ra 0(sp)
    lw s0 4(sp)
    lw s1 8(sp)
    lw s2 12(sp)
    addi sp sp 16

    jr ra

invalid_n:
    li a0 36
    j exit