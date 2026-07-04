.globl dot

.text
# =======================================================
# FUNCTION: Dot product of 2 int arrays
# Arguments:
#   a0 (int*) is the pointer to the start of arr0
#   a1 (int*) is the pointer to the start of arr1
#   a2 (int)  is the number of elements to use
#   a3 (int)  is the stride of arr0
#   a4 (int)  is the stride of arr1
# Returns:
#   a0 (int)  is the dot product of arr0 and arr1
# Exceptions:
#   - If the number of elements to use is less than 1,
#     this function terminates the program with error code 36
#   - If the stride of either array is less than 1,
#     this function terminates the program with error code 37
# =======================================================
dot:

    # Prologue
    addi sp sp -4
    sw ra 0(sp)

    bge x0 a2 invalid_n # error handler
    bge x0 a3 invalid_step
    bge x0 a4 invalid_step

    mv t0 x0    # use t0 as sum

loop_start:
    bge x0 a2 loop_end

    lw t1 0(a0) # load current values to reg
    lw t2 0(a1)

    mul t3 t1 t2
    add t0 t0 t3    # t0 += t1 * t2

    addi t6 x0 4
    mul t4 a3 t6 # get step addr for arr 0
    mul t5 a4 t6 # get step addr for arr 1

    add a0 a0 t4    # shift words
    add a1 a1 t5
    addi a2 a2 -1

    j loop_start

loop_end:
    mv a0 t0

    # Epilogue
    lw ra 0(sp)
    addi sp sp 4

    jr ra

invalid_n:
    li a0 36
    j exit

invalid_step:
    li a0 37
    j exit