// SPDX-License-Identifier: MIT
// The sequence of T4 Q2 in a loop of 100 iterations: an ALU result that is the
// address of the store behind it. t1 is half the address of buf, so a1 = t1 + t1
// is the address of buf. The counter is decremented two instructions before the
// branch that reads it, so on every variant only the sequence can stall. Four
// nops separate the loop from the code around it. main returns 0 when the store
// reached buf + 4.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    la      t2, buf
    srli    t1, t2, 1
    li      t0, 100
    nop
    nop
    nop
    nop
loop:
    addi    t0, t0, -1
    add     a1, t1, t1
    sw      t1, 4(a1)
    bnez    t0, loop
done:
    nop
    nop
    nop
    nop
    lw      a0, 4(t2)
    bne     a0, t1, fail
    la      a0, message
    call    puts
    li      a0, 0
    j       leave
fail:
    li      a0, 1
leave:
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .data
    .balign 16
buf:
    .word 0, 0, 0, 0

    .section .rodata
message:
    .string "addrstore: 100 iterations"
