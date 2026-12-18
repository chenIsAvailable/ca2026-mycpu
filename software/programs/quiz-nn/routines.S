// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    add     a1, a1, a0
    slli    t0, a0, 2
    add     a1, a1, t0
    slli    t0, a0, 3
    add     a1, a1, t0
    slli    t0, a0, 5
    add     a1, a1, t0
    slli    t0, a0, 7
    add     a1, a1, t0
    slli    t0, a0, 10
    add     a1, a1, t0
    mv      a0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)
    slli    t1, a0, 7
    slli    t2, a0, 1
    add     t1, t1, t2
    add     a0, t0, t1
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    lui     t4, %hi(quiz_states)
    addi    t4, t4, %lo(quiz_states)
    slli    t0, a1, 7
    slli    t2, a1, 1
    add     t0, t0, t2
    add     t0, t0, t4
    slli    t1, a0, 7
    slli    t2, a0, 1
    add     t1, t1, t2
    add     t1, t1, t4
    li      t2, 32
copy_loop:
    lw      t3, 0(t0)
    sw      t3, 0(t1)
    addi    t0, t0, 4
    addi    t1, t1, 4
    addi    t2, t2, -1
    bne     t2, zero, copy_loop
    lhu     t3, 0(t0)
    sh      t3, 0(t1)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    slt     t3, a1, zero
    mv      t1, a0
    mv      t2, a1
    bge     t2, zero, m16_abs_done
    sub     t2, zero, t2
m16_abs_done:
    li      t0, 0
m16_loop:
    beq     t2, zero, m16_mul_done
    andi    t4, t2, 1
    beq     t4, zero, m16_skip_add
    add     t0, t0, t1
m16_skip_add:
    slli    t1, t1, 1
    srli    t2, t2, 1
    j       m16_loop
m16_mul_done:
    beq     t3, zero, m16_done
    sub     t0, zero, t0
m16_done:
    mv      a0, t0
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi    sp, sp, -32
    sw      ra, 28(sp)
    sw      s0, 24(sp)
    sw      s1, 20(sp)
    sw      s2, 16(sp)
    sw      s3, 12(sp)
    sw      s4, 8(sp)
    sw      s5, 4(sp)
    mv      s0, a1
    mv      s1, a0
    addi    s4, s0, 50
    lh      s2, 48(s0)
    slli    s2, s2, 12
    li      s3, 8
net_loop:
    lh      a0, 0(s0)
    mv      a1, s1
    jal     ra, quiz_mul16
    srai    t0, a0, 12
    lh      t1, 16(s0)
    add     t0, t0, t1
    li      t1, 16384
    add     t0, t0, t1
    blt     t0, zero, net_act_zero
    li      t1, 32767
    blt     t1, t0, net_act_max
    j       net_act_ready
net_act_zero:
    li      t0, 0
    j       net_act_ready
net_act_max:
    li      t0, 32767
net_act_ready:
    srli    t1, t0, 10
    andi    t2, t0, 1023
    slli    t3, t1, 1
    add     t3, s4, t3
    lh      s5, 0(t3)
    lh      t4, 2(t3)
    sub     a0, t4, s5
    mv      a1, t2
    jal     ra, quiz_mul16
    srai    a0, a0, 10
    add     a0, a0, s5
    lh      t0, 32(s0)
    mv      a1, a0
    mv      a0, t0
    jal     ra, quiz_mul16
    add     s2, s2, a0
    addi    s0, s0, 2
    addi    s3, s3, -1
    bne     s3, zero, net_loop
    srai    a0, s2, 12
    lw      s5, 4(sp)
    lw      s4, 8(sp)
    lw      s3, 12(sp)
    lw      s2, 16(sp)
    lw      s1, 20(sp)
    lw      s0, 24(sp)
    lw      ra, 28(sp)
    addi    sp, sp, 32
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    bne     a0, zero, dfs_rec
    mv      a0, a1
    ret
dfs_rec:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    sw      s1, 4(sp)
    mv      s0, a0
    mv      s1, a1
    addi    a0, s0, -1
    mv      a1, s1
    jal     ra, quiz_dfs
    xor     t0, s1, s0
    add     a0, a0, t0
    lw      s1, 4(sp)
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_dfs, .-quiz_dfs
