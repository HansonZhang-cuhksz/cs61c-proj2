.globl read_matrix

.text
# ==============================================================================
# FUNCTION: Allocates memory and reads in a binary file as a matrix of integers
#
# FILE FORMAT:
#   The first 8 bytes are two 4 byte ints representing the # of rows and columns
#   in the matrix. Every 4 bytes afterwards is an element of the matrix in
#   row-major order.
# Arguments:
#   a0 (char*) is the pointer to string representing the filename
#   a1 (int*)  is a pointer to an integer, we will set it to the number of rows
#   a2 (int*)  is a pointer to an integer, we will set it to the number of columns
# Returns:
#   a0 (int*)  is the pointer to the matrix in memory
# Exceptions:
#   - If malloc returns an error,
#     this function terminates the program with error code 26
#   - If you receive an fopen error or eof,
#     this function terminates the program with error code 27
#   - If you receive an fclose error or eof,
#     this function terminates the program with error code 28
#   - If you receive an fread error or eof,
#     this function terminates the program with error code 29
# ==============================================================================
read_matrix:

    # Prologue
    addi sp sp -36
    sw ra 0(sp)
    sw s0 4(sp) # s0 is the file descriptor
    sw s1 8(sp) # s1 is the address of row (a1)
    sw s2 12(sp) # s2 is the address of col (a2)
    sw s3 16(sp) 
    sw s4 20(sp)
    sw s5 24(sp) # s5 is row number
    sw s6 28(sp) # s6 is col number
    sw s7 32(sp) # s7 is result ptr

    mv s1 a1
    mv s2 a2
    li s3 -1
    li s4 4 # The number of bytes to read 

    # Call fopen
    # Set args
    mv a0 a0    # Ptr to filename
    li a1 0     # 0 means only read

    jal ra fopen
    beq a0 s3 fopen_error

    mv s0 a0    # a0 is the file descriptor
    # End calling fopen


    
    # Call fread 
    # This is for row number
    # Set args
    mv a0 s0 # a0 is the file descriptor
    mv a1 s1 # a1 is the address to store row number
    mv a2 s4 # Read 4 bytes from file

    # Calliing fread
    jal ra fread
    bne a0 s4 fread_error

    lw s5 0(s1)
    # End calling fread


    # Call fread 
    # This is for col number
    # Set args
    mv a0 s0 # a0 is the file descriptor
    mv a1 s2 # a1 is the address to store col number
    mv a2 s4 # Read 4 bytes from file

    # Calliing fread
    jal ra fread
    bne a0 s4 fread_error

    lw s6 0(s2)
    # End calling fread


    # Calling malloc for heap space
    # Set args
    mul a0 s5 s6
    mul a0 a0 s4   # a0 now is the total space to allocate

    # Call malloc
    jal ra malloc
    beq a0 x0 malloc_error

    mv s7 a0
    # End calling malloc

    # Call fread for whole array
    # Set args
    mv a0 s0    # file descriptor
    mv a1 s7
    mul a2 s5 s6
    mul a2 a2 s4

    # Call fread and prey
    jal ra fread
    mul t0 s5 s6
    mul t0 t0 s4
    bne t0 a0 fread_error
    # End calling fread

    # Call fclose
    # Set args
    mv a0 s0
    # Call fclose
    jal ra fclose
    beq a0 s3 fclose_error
    # End calling fclose

    mv a0 s7

    # Epilogue
    
    lw ra 0(sp)
    lw s0 4(sp) # s0 is the file descriptor
    lw s1 8(sp) # s1 is the address of row (a1)
    lw s2 12(sp) # s2 is the address of col (a2)
    lw s3 16(sp) 
    lw s4 20(sp)
    lw s5 24(sp) # s5 is row number
    lw s6 28(sp) # s6 is col number
    lw s7 32(sp) # s7 is result ptr
    addi sp sp 36

    jr ra

    

fopen_error:
    li a0 27
    j exit

fread_error:
    li a0 29
    j exit

fclose_error:
    li a0 28
    j exit

malloc_error:
    li a0 26
    j exit