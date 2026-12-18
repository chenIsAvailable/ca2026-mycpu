// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    li      t1, 0
mulu_loop:
    andi    t0, a1, 1
    beqz    t0, mulu_skip
    add     t1, t1, a0
mulu_skip:
    slli    a0, a0, 1
    srli    a1, a1, 1
    bne     a1, x0, mulu_loop
    mv      a0, t1
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    slt     t4, a0, zero
    slt     t5, a1, zero
    xor     t4, t4, t5
    bge     a0, zero, qmul_abs_a
    sub     a0, zero, a0
qmul_abs_a:
    bge     a1, zero, qmul_abs_b
    sub     a1, zero, a1
qmul_abs_b:
    li      t0, 0
    mv      t1, a0
    mv      t2, a1
qmul_loop:
    beq     t2, zero, qmul_mul_done
    andi    t3, t2, 1
    beq     t3, zero, qmul_skip
    add     t0, t0, t1
qmul_skip:
    slli    t1, t1, 1
    srli    t2, t2, 1
    j       qmul_loop
qmul_mul_done:
    li      t1, 16384
    add     t0, t0, t1
    srli    t0, t0, 15
    beq     t4, zero, qmul_pos
    sub     a0, zero, t0
    ret
qmul_pos:
    mv      a0, t0
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    li      t0, 0
    li      t1, 0
    li      t2, 32
udiv_loop:
    srli    t4, t1, 31
    slli    t1, t1, 1
    srli    t3, a0, 31
    or      t1, t1, t3
    slli    a0, a0, 1
    slli    t0, t0, 1
    bnez    t4, udiv_sub
    bltu    t1, a1, udiv_skip
udiv_sub:
    sub     t1, t1, a1
    ori     t0, t0, 1
udiv_skip:
    addi    t2, t2, -1
    bnez    t2, udiv_loop
    mv      a0, t0
    mv      a1, t1
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    li      t0, 0
    li      t1, 0x40000000
isqrt_loop:
    beq     t1, zero, isqrt_done
    add     t2, t0, t1
    bltu    a0, t2, isqrt_skip
    sub     a0, a0, t2
    srli    t0, t0, 1
    add     t0, t0, t1
    j       isqrt_next
isqrt_skip:
    srli    t0, t0, 1
isqrt_next:
    srli    t1, t1, 2
    j       isqrt_loop
isqrt_done:
    mv      a1, a0
    mv      a0, t0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    blt     a0, a1, smin_done
    mv      a0, a1
smin_done:
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    li      t0, 0
    srli    t1, a0, 16
    bnez    t1, clz_8
    addi    t0, t0, 16
    slli    a0, a0, 16
clz_8:
    srli    t1, a0, 24
    bnez    t1, clz_4
    addi    t0, t0, 8
    slli    a0, a0, 8
clz_4:
    srli    t1, a0, 28
    bnez    t1, clz_2
    addi    t0, t0, 4
    slli    a0, a0, 4
clz_2:
    srli    t1, a0, 30
    bnez    t1, clz_1
    addi    t0, t0, 2
    slli    a0, a0, 2
clz_1:
    srli    t1, a0, 31
    bnez    t1, clz_done
    addi    t0, t0, 1
clz_done:
    mv      a0, t0
    ret
    .size quiz_clz5, .-quiz_clz5
