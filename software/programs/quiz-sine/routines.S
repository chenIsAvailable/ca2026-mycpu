// SPDX-License-Identifier: MIT
// quiz-sine: write the routines of Problem D of the quiz here, in RV32I
// assembly. The contracts are in quiz-sine.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// The harness gives no table: the coefficients A, B and C of quiz_sinq are yours
// to derive and to place (quiz-sine.h says how), and so is Q = 1024.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = the BF16 pattern of the binary32 pattern a0 (no NaN)
    srli    t0, a0, 16
    andi    t0, t0, 1
    lui     t1, 8
    addi    t1, t1, -1
    add     t1, t1, t0
    add     a0, a0, t1
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of the angle a0 is negative
    srli    t0, a0, 11
    andi    a1, t0, 1
    andi    t1, a0, 2047
    li      t2, 1024
    bltu    t2, t1, fold_mirror
    mv      a0, t1
    ret
fold_mirror:
    li      t2, 2048
    sub     a0, t2, t1
    ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, the product below 2^32
    li      t0, 0
    mv      t1, a0
    mv      t2, a1
mq15_loop:
    beq     t2, zero, mq15_done
    andi    t3, t2, 1
    beq     t3, zero, mq15_skip
    add     t0, t0, t1
mq15_skip:
    slli    t1, t1, 1
    srli    t2, t2, 1
    j       mq15_loop
mq15_done:
    srli    a0, t0, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q
    addi    sp, sp, -16
    sw      ra, 12(sp)
    slli    t0, a0, 5
    sw      t0, 8(sp)
    mv      a0, t0
    mv      a1, t0
    jal     ra, quiz_mulq15
    sw      a0, 4(sp)
    li      a0, 2269
    lw      a1, 4(sp)
    jal     ra, quiz_mulq15
    li      t0, 20922
    sub     t0, t0, a0
    sw      t0, 0(sp)
    lw      a0, 4(sp)
    lw      a1, 0(sp)
    jal     ra, quiz_mulq15
    li      t0, 51421
    sub     t0, t0, a0
    lw      a0, 8(sp)
    mv      a1, t0
    jal     ra, quiz_mulq15
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_sinq, .-quiz_sinq
