# ======================================================================
# FILE KIEM THU DOC LAP TINH NANG TC2 (BIEN DICH NGUOC)
# Khong phu thuoc vao Code.asm. Chi can Assemble va Run tren MARS.
# ======================================================================

.data
str_nl:       .asciiz "\n"

# ----------------------------------
# DU LIEU CAC TEST CASE (MA MAY SAN)
# ----------------------------------
name_tc1: .asciiz "=== TC1: X1 (O1 OFF) e = a + (b - 3) ==="
name_tc2: .asciiz "=== TC2: X1 (O1 ON)  e = a + (b - 3) ==="
name_tc3: .asciiz "=== TC3: Demo 5 (O1 ON) h = (a < b) + (c < d) - 1 ==="
name_tc4: .asciiz "=== TC4: Immediate & offset am/duong bien ==="
name_tc5: .asciiz "=== TC5: Lenh R mo rong & thanh ghi bien ==="
name_tc6: .asciiz "=== TC6: Lenh khong ho tro (unknown) ==="
name_tc7: .asciiz "=== TC7: Vung code rong (0 lenh) ==="

.align 2
tc1_start:
    .word 0x8c8f0000, 0x8c8e0004, 0x200d0003, 0x01cd7022
    .word 0x01ee7820, 0xac8f0010, 0x01e01020, 0x03e00008
tc1_end:

tc2_start:
    .word 0x8c8f0000, 0x8c8e0004, 0x21cefffd, 0x01ee7820
    .word 0xac8f0010, 0x01e01020, 0x03e00008
tc2_end:

tc3_start:
    .word 0x8c8f0000, 0x8c8e0004, 0x01ee782a, 0x8c8e0008
    .word 0x8c8d000c, 0x01cd702a, 0x01ee7820, 0x21efffff
    .word 0xac8f001c, 0x01e01020, 0x03e00008
tc3_end:

tc4_start:
    .word 0x2129fffd, 0x21080000, 0x21087fff, 0x21088001
    .word 0x21088000, 0x2108ffff, 0x8fb0fffc, 0xafbf000c
tc4_end:

tc5_start:
    .word 0x01095024, 0x014b6025, 0x018d7026, 0x0217782a
    .word 0x00233820, 0x035be022, 0x03200008, 0x03c00008
tc5_end:

tc6_start:
    .word 0x00000000, 0x01090018, 0x08000000, 0x34080001
tc6_end:

tc7_start:
tc7_end:

tc_names:  .word name_tc1, name_tc2, name_tc3, name_tc4, name_tc5, name_tc6, name_tc7
tc_starts: .word tc1_start, tc2_start, tc3_start, tc4_start, tc5_start, tc6_start, tc7_start
tc_ends:   .word tc1_end, tc2_end, tc3_end, tc4_end, tc5_end, tc6_end, tc7_end

# ==================================
# VUNG DU LIEU TC2 (BIEN DICH NGUOC)
# ==================================
str_sp3:      .asciiz "   "
str_comma:    .asciiz ", "
str_lparen:   .asciiz "("
str_rparen:   .asciiz ")"
str_unknown:  .asciiz "unknown"

mnem_add:     .asciiz "add "
mnem_sub:     .asciiz "sub "
mnem_and:     .asciiz "and "
mnem_or:      .asciiz "or "
mnem_xor:     .asciiz "xor "
mnem_slt:     .asciiz "slt "
mnem_jr:      .asciiz "jr "
mnem_addi:    .asciiz "addi "
mnem_lw:      .asciiz "lw "
mnem_sw:      .asciiz "sw "

r00: .asciiz "$zero"
r01: .asciiz "$at"
r02: .asciiz "$v0"
r03: .asciiz "$v1"
r04: .asciiz "$a0"
r05: .asciiz "$a1"
r06: .asciiz "$a2"
r07: .asciiz "$a3"
r08: .asciiz "$t0"
r09: .asciiz "$t1"
r10: .asciiz "$t2"
r11: .asciiz "$t3"
r12: .asciiz "$t4"
r13: .asciiz "$t5"
r14: .asciiz "$t6"
r15: .asciiz "$t7"
r16: .asciiz "$s0"
r17: .asciiz "$s1"
r18: .asciiz "$s2"
r19: .asciiz "$s3"
r20: .asciiz "$s4"
r21: .asciiz "$s5"
r22: .asciiz "$s6"
r23: .asciiz "$s7"
r24: .asciiz "$t8"
r25: .asciiz "$t9"
r26: .asciiz "$k0"
r27: .asciiz "$k1"
r28: .asciiz "$gp"
r29: .asciiz "$sp"
r30: .asciiz "$fp"
r31: .asciiz "$ra"

.align 2
reg_table:
    .word r00, r01, r02, r03, r04, r05, r06, r07
    .word r08, r09, r10, r11, r12, r13, r14, r15
    .word r16, r17, r18, r19, r20, r21, r22, r23
    .word r24, r25, r26, r27, r28, r29, r30, r31


.text
.globl main
# --------------------------------------------------------------
# main: chay tuan tu 7 test case de kiem thu doc lap TC2.
# --------------------------------------------------------------
main:
    li    $s0, 0               # chi so test case i = 0..6
main_tc_loop:
    li    $t0, 7
    bge   $s0, $t0, main_tc_exit

    sll   $t1, $s0, 2          # offset = i * 4

    # In tieu de test case
    lw    $a0, tc_names($t1)
    li    $v0, 4
    syscall
    la    $a0, str_nl
    syscall

    # Goi disasm_all(tc_starts[i], tc_ends[i])
    lw    $a0, tc_starts($t1)
    lw    $a1, tc_ends($t1)
    jal   disasm_all

    # In dong trong ngan cach
    li    $v0, 4
    la    $a0, str_nl
    syscall

    addiu $s0, $s0, 1
    j     main_tc_loop

main_tc_exit:
    li    $v0, 10
    syscall


# ==================================
# CAC THU TUC TC2 (BIEN DICH NGUOC)
# ==================================

# --------------------------------------------------------------
# disasm_all: duyet vung code va in tung lenh dang hex + hop ngu.
# Input : $a0 = dia chi dau vung code, $a1 = dia chi ket thuc (code_ptr).
# Output: khong co (in ra man hinh).
# Stack : 16 byte; 12($sp)=$ra, 8($sp)=$s0, 4($sp)=$s1.
# Doi   : $t*, $a0, $v0.
# --------------------------------------------------------------
disasm_all:
    addiu $sp, $sp, -16
    sw    $ra, 12($sp)
    sw    $s0, 8($sp)
    sw    $s1, 4($sp)

    move  $s0, $a0
    move  $s1, $a1
da_loop:
    bge   $s0, $s1, da_done
    lw    $a0, 0($s0)
    jal   disasm_one
    addiu $s0, $s0, 4
    j     da_loop

da_done:
    lw    $s1, 4($sp)
    lw    $s0, 8($sp)
    lw    $ra, 12($sp)
    addiu $sp, $sp, 16
    jr    $ra


# --------------------------------------------------------------
# disasm_one: giai ma va in 1 lenh 32-bit theo dinh dang:
#             0x........   <lenh hop ngu>
# Input : $a0 = ma may 32-bit.
# Output: khong co (in 1 dong ra man hinh).
# Stack : 24 byte; 20($sp)=$ra, 16($sp)=$s0 (inst), 12($sp)=$s1 (rs),
#         8($sp)=$s2 (rt), 4($sp)=$s3 (rd), 0($sp)=$s4 (signed imm).
# Doi   : $t0, $t1, $t2, $a0, $v0.
# --------------------------------------------------------------
disasm_one:
    addiu $sp, $sp, -24
    sw    $ra, 20($sp)
    sw    $s0, 16($sp)
    sw    $s1, 12($sp)
    sw    $s2, 8($sp)
    sw    $s3, 4($sp)
    sw    $s4, 0($sp)

    move  $s0, $a0

    move  $a0, $s0
    li    $v0, 34
    syscall
    li    $v0, 4
    la    $a0, str_sp3
    syscall

    srl   $t0, $s0, 26         # op = bits 31..26
    srl   $s1, $s0, 21
    andi  $s1, $s1, 0x1F       # rs = bits 25..21
    srl   $s2, $s0, 16
    andi  $s2, $s2, 0x1F       # rt = bits 20..16
    srl   $s3, $s0, 11
    andi  $s3, $s3, 0x1F       # rd = bits 15..11
    andi  $t1, $s0, 0x3F       # funct = bits 5..0
    sll   $s4, $s0, 16
    sra   $s4, $s4, 16         # imm mo rong dau 16-bit -> 32-bit

    beq   $t0, $zero, do_fmt_r
    li    $t2, 8
    beq   $t0, $t2, do_addi
    li    $t2, 35
    beq   $t0, $t2, do_lw
    li    $t2, 43
    beq   $t0, $t2, do_sw
    j     do_unknown

do_fmt_r:
    li    $t2, 0x08
    beq   $t1, $t2, do_r_jr
    la    $a0, mnem_add
    li    $t2, 0x20
    beq   $t1, $t2, do_r_3reg
    la    $a0, mnem_sub
    li    $t2, 0x22
    beq   $t1, $t2, do_r_3reg
    la    $a0, mnem_and
    li    $t2, 0x24
    beq   $t1, $t2, do_r_3reg
    la    $a0, mnem_or
    li    $t2, 0x25
    beq   $t1, $t2, do_r_3reg
    la    $a0, mnem_xor
    li    $t2, 0x26
    beq   $t1, $t2, do_r_3reg
    la    $a0, mnem_slt
    li    $t2, 0x2A
    beq   $t1, $t2, do_r_3reg
    j     do_unknown

do_r_jr:
    li    $v0, 4
    la    $a0, mnem_jr
    syscall
    move  $a0, $s1
    jal   print_reg
    j     do_end_line

do_r_3reg:
    li    $v0, 4
    syscall
    move  $a0, $s3
    jal   print_reg
    li    $v0, 4
    la    $a0, str_comma
    syscall
    move  $a0, $s1
    jal   print_reg
    li    $v0, 4
    la    $a0, str_comma
    syscall
    move  $a0, $s2
    jal   print_reg
    j     do_end_line

do_addi:
    li    $v0, 4
    la    $a0, mnem_addi
    syscall
    move  $a0, $s2
    jal   print_reg
    li    $v0, 4
    la    $a0, str_comma
    syscall
    move  $a0, $s1
    jal   print_reg
    li    $v0, 4
    la    $a0, str_comma
    syscall
    li    $v0, 1
    move  $a0, $s4
    syscall
    j     do_end_line

do_lw:
    la    $a0, mnem_lw
    j     do_mem
do_sw:
    la    $a0, mnem_sw
do_mem:
    li    $v0, 4
    syscall
    move  $a0, $s2
    jal   print_reg
    li    $v0, 4
    la    $a0, str_comma
    syscall
    li    $v0, 1
    move  $a0, $s4
    syscall
    li    $v0, 4
    la    $a0, str_lparen
    syscall
    move  $a0, $s1
    jal   print_reg
    li    $v0, 4
    la    $a0, str_rparen
    syscall
    j     do_end_line

do_unknown:
    li    $v0, 4
    la    $a0, str_unknown
    syscall

do_end_line:
    li    $v0, 4
    la    $a0, str_nl
    syscall

    lw    $s4, 0($sp)
    lw    $s3, 4($sp)
    lw    $s2, 8($sp)
    lw    $s1, 12($sp)
    lw    $s0, 16($sp)
    lw    $ra, 20($sp)
    addiu $sp, $sp, 24
    jr    $ra


# --------------------------------------------------------------
# print_reg: in ten thanh ghi MIPS tu so hieu 0..31.
# Input : $a0 = so hieu thanh ghi (0..31).
# Output: khong co (in chuoi ten thanh ghi ra man hinh).
# Doi   : $t0, $a0, $v0.
# --------------------------------------------------------------
print_reg:
    andi  $t0, $a0, 0x1F
    sll   $t0, $t0, 2
    lw    $a0, reg_table($t0)
    li    $v0, 4
    syscall
    jr    $ra