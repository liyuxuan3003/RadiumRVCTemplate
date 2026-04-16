/******* RISC-V ldscript.ld *******/

/* Set entry as _start */
/* The startup.s should use label "_start" with section ".init" */
ENTRY( _start )

/* Set memory */
/* ROM: base = 0x0000_0000, size = 0x0000_8000 */
/* RAM: base = 0x2000_0000, size = 0x0000_8000 */
MEMORY
{
    ROM (rx)  : ORIGIN = 0x00000000, LENGTH = 0x8000
    RAM (rwx) : ORIGIN = 0x20000000, LENGTH = 0x8000
}

/* Set stack size */
/* STACK: size = 0x0001_0000 */
PROVIDE( __stack_size = 0x1000 );

/* Set section */
SECTIONS
{
    /* Section .init */
    /* .init is used by startup.s  */
    /* .init should not be sorted with other section to be entry point */
    .init : ALIGN(4)
    {
        KEEP(*(SORT_NONE(.init)))
    } >ROM

    /* Link Grammar */
    /* Link script will arrange sections from objs into a new sections distribution
    /* The * outside bracket means match all objs
    /* --------------------------------
        output-section : condition
        {
            *(input-section-1)
            *(input-section-2)
        }
    -------------------------------- **/
    /* Use __section_beg and __section_end to save address range of every section */
    /* The . means current address */

    /* Section .text */
    /* .text will be stored in ROM */
    /* .text contains instructions of program */
    /* (.text)              : text section */
    /* (.text.*)            : text section with suffix */
    /* (.gnu.linkonce.t)    : text section of c++ template */
    .text : ALIGN(4)
    {
        __text_beg = .;
        *(.text)
        *(.text.*)
        *(.gnu.linkonce.t.*)
        __text_end = .;
    } >ROM

    /* Section .eh_frame */
    /* .eh_frame will be stored in ROM */
    /* .eh_frame contains debug info for stack unwinding */
    /* DO NOT REMOVE, or link will not work */
    /* (.eh_frame.*)        : debug info */
    .eh_frame : ALIGN(4) 
    {
        __eh_frame_beg = .;
        *(.eh_frame.*)
        __eh_frame_end = .;
    } >ROM

    /* Section .rodata */
    /* .rodata will be stored in ROM */
    /* .rodata contains const static variable */
    /* (.rodata)            : readonly data section */
    /* (.rodata.*)          : readonly data section with suffix */
    /* (.srodata)           : small readonly data section */
    /* (.srodata.*)         : small readonly data section with suffix */
    /* (.gnu.linkonce.r)    : readonly data section of c++ template */
    .rodata : ALIGN(4) 
    {
        __rodata_beg = .;
        *(.rodata)
        *(.rodata.*)
        *(.srodata)
        *(.srodata.*)
        *(.gnu.linkonce.r.*)
        __rodata_end = .;
    } >ROM


    /* The initial value of .data in ROM will be right after .rodata */
    __data_init_beg = .;

    /* Section .data */
    /* .rodata will be stored in RAM, but its initial value will be stored in ROM */
    /* .rodata required memory copy in startup.s */
    /* .rodata contains non-const static variable with initial value */
    /* AT(__data_init_beg) mark where to store initial value */
    /* PROVIDE(...) means weak definition, will be override if define somewhere else */
    /* __global_pointer$ is used for faster access to small static data */
    /* __global_pointer$ should be in the middle of small static data */
    /* The suffix $ in __gloabl_pointer$ is convention */
    /* The 12-bits sign-extend imm means range of 0x1000, so +0x800 is middle */
    /* (.data)              : data section */
    /* (.data.*)            : data section with suffix */
    /* (.gnu.linkonce.d)    : data section of c++ template */
    /* (.sdata)             : small data section */
    /* (.sdata.*)           : small data section with suffix */
    /* (.gnu.linkonce.s)    : small data section of c++ template */
    .data : AT(__data_init_beg) ALIGN(4)
    {
        __data_beg = .;
        *(.data)
        *(.data.*)
        *(.gnu.linkonce.d.*)
        PROVIDE(__global_pointer$ = . + 0x800);
        *(.sdata)
        *(.sdata.*)
        *(.gnu.linkonce.s.*)
        __data_end = .;
    } >RAM

    /* Section .bss */
    /* .bss will be stored in RAM */
    /* .bss required zero filled in startup.s */
    /* .bss contains non-const static variable without initial value */
    /* All static variable without initial value will init by zero */
    /* (.bss)               : bss section */
    /* (.bss.*)             : bss section with suffix */
    /* (.gnu.linkonce.d)    : bss section of c++ template */
    .bss : ALIGN(4)
    {
        __bss_beg = .;
        *(.bss)
        *(.bss.*)
        *(.gnu.linkonce.b.*)
        __bss_end = .;
    } >RAM

    /* Section .heap */
    /* .heap will be stored in RAM */
    /* .heap prvoides spaces for varaible created by malloc */
    /* .heap is manually managed */
    /* Move address to bottom of stack */
    .heap : ALIGN(4)
    {
        __heap_beg = .;
        . = ORIGIN(RAM) + LENGTH(RAM) - __stack_size;
        __heap_end = .;
    } >RAM

    /* Section .stack */
    /* .stack will be stored in RAM */
    /* .stack prvoides spaces for local varaible inside function */
    /* .stack is automatically managed */
    /* Shift address with stack size */
    .stack : ALIGN(4)
    {
        __stack_beg = .;
        . += __stack_size;
        __stack_end = .;
    } >RAM
}
