######## RISC-V startup.s ########

# Declare _start as a global symbol, to be found in ldscript
.global _start

# Use section .init
.section .init

# Label _start
_start:
    # Init global pointer
    # gp stores the global pointer, which point to the middle of small data section
    # .opition push     : local settings begin
    # .opition pop      : local settings end
    # .opition norelax  : always expand la to aupic + addi
    # la is basically same as li, but load a varaible instead of immediate
    # la gp should be handle with norelax, because assembler may have some special treatment of gp
    .option push 
    .option	norelax 
    la gp, __global_pointer$
    .option	pop 

    # Init stack pointer
    # sp stores the stack pointer, whcih should initially point to the top of stack
    la sp, __stack_end

    # Section .data init (copy from rom to ram)
    # a0 = addr of source (+4 in every loop)
	la a0, __data_init_beg
    # a1 = addr of target (+4 in every loop)
	la a1, __data_beg
    # a2 = addr of target border
	la a2, __data_end
    # Loop of .data init
_init_data_loop:
    # Read init value from source
	lw t0, (a0)
    # Write init value to target
	sw t0, (a1)
    # +4 for source address
	addi a0, a0, 4
    # +4 for target address
	addi a1, a1, 4
    # Loop if current target address < __data_end
	bltu a1, a2, _init_data_loop

    # Section .bss init (fill zero to ram)
    # a0 = addr of target (+4 in every loop)
	la a0, __bss_beg
    # a1 = addr of target border
	la a1, __bss_end
    # Loop of .bss init
_init_bss_loop:
    # Write zero to target
	sw zero, (a0)
    # +4 for target address
	addi a0, a0, 4
    # Loop if current target address < _bss_end
	bltu a0, a1, _init_bss_loop

    # Call main
    call main

    # Halt
    li a0, 0x60000000
    li a1, 1
    sw a1, (a0)
