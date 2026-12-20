.data

reg_d: .word 0 # thanh ghi TR(d)
code_ptr:.word 0 #con tro code_ptr ghi vao vung code
vars:   .word 13, 25, 3, 97, 0, 0, 0, 0     # thay a, d theo tham so m cua nhom
code:   .space 512                           # vung chua ma may, toi da 128 lenh





.text
.globl main
main:
	jal  init
	li   $a0, 0
	jal  gen_var                       # a
	li   $a0, 1
	jal  gen_var                       # b
	li   $a0, 3
	jal  gen_const                     # 3
	li   $a0, 45
	jal  gen_op                        # -
	li   $a0, 43
	jal  gen_op                        # +
	li   $a0, 4
	jal  gen_end                       # e = (bien thu 4)

	la   $s0, code                     # in ma may, moi lenh 1 dong
	lw   $s1, code_ptr
print_loop:
	beq  $s0, $s1, run
	lw   $a0, 0($s0)
	li   $v0, 34
	syscall
	li   $a0, 10
	li   $v0, 11
	syscall
	addi $s0, $s0, 4
	j    print_loop
run:
	la   $a0, vars
	la   $t9, code
	jalr $t9                           # chay ma vua sinh
	move $a0, $v0
	li   $v0, 1
	syscall                            # phai in 35
	li   $v0, 10
	syscall

init:
	la   $t8, code
	sw   $t8, code_ptr
	sw   $zero, reg_d                  # d = 0
	jr   $ra
# gen_const: $a0 = n. Sinh addi TR(d), $zero, n ; d++
#	thay doi: $a0-$a3, $v0, $t8, $t9, reg_d

# enc_r: $a0 = rs, $a1 = rt, $a2 = rd, $a3 = funct
#	output: $v0 = ma may dang R (op = 0, shamt = 0); thay doi: $v0
enc_r:
	move $v0, $a0                  # rs (op = 0 nen bo qua)
	sll  $v0, $v0, 5
	or   $v0, $v0, $a1             # noi rt
	sll  $v0, $v0, 5
	or   $v0, $v0, $a2             # noi rd
	sll  $v0, $v0, 11              # cho shamt (5 bit) va funct (6 bit)
	or   $v0, $v0, $a3             # noi funct
	jr   $ra

# enc_i: $a0 = op, $a1 = rs, $a2 = rt, $a3 = immediate (co the am)
#	output: $v0 = ma may dang I; thay doi: $v0, $a3
enc_i:
	move $v0, $a0                  # op
	sll  $v0, $v0, 5
	or   $v0, $v0, $a1             # noi rs
	sll  $v0, $v0, 5
	or   $v0, $v0, $a2             # noi rt
	sll  $v0, $v0, 16
	andi $a3, $a3, 0xFFFF          # chi giu 16 bit thap (xu ly so am)
	or   $v0, $v0, $a3             # noi immediate
	jr   $ra

# emit: $a0 = mot lenh 32 bit
#	output: khong; ghi lenh vao [code_ptr] roi code_ptr += 4; thay doi: $t8
emit:
	lw   $t8, code_ptr
	sw   $a0, 0($t8)
	addi $t8, $t8, 4
	sw   $t8, code_ptr
	jr   $ra


gen_const:
	addi $sp, $sp, -4
	sw   $ra, 0($sp)
	move $a3, $a0                      # immediate = n
	lw   $t8, reg_d
	li   $t9, 15
	sub  $a2, $t9, $t8                 # rt = TR(d) = 15 - d
	li   $a0, 8                        # op addi
	li   $a1, 0                        # rs = $zero
	jal  enc_i
	move $a0, $v0
	jal  emit
	lw   $t8, reg_d
	addi $t8, $t8, 1                   # d++
	sw   $t8, reg_d
	lw   $ra, 0($sp)
	addi $sp, $sp, 4
	jr   $ra

# gen_var: $a0 = k. Sinh lw TR(d), 4k($a0) ; d++
gen_var:
	addi $sp, $sp, -4
	sw   $ra, 0($sp)
	sll  $a3, $a0, 2                   # immediate = 4k
	lw   $t8, reg_d
	li   $t9, 15
	sub  $a2, $t9, $t8                 # rt = TR(d)
	li   $a0, 35                       # op lw
	li   $a1, 4                        # rs = $a0 (so hieu 4)
	jal  enc_i
	move $a0, $v0
	jal  emit
	lw   $t8, reg_d
	addi $t8, $t8, 1
	sw   $t8, reg_d
	lw   $ra, 0($sp)
	addi $sp, $sp, 4
	jr   $ra

# gen_op: $a0 = ky tu phep toan ('+', '-', '<').
# Sinh TR(d-2) = TR(d-2) phep TR(d-1) ; d--
gen_op:
	addi $sp, $sp, -4
	sw   $ra, 0($sp)
	li   $a3, 0x20                     # add
	beq  $a0, 43, op_go                # '+'
	li   $a3, 0x22                     # sub
	beq  $a0, 45, op_go                # '-'
	li   $a3, 0x2A                     # con lai la '<' -> slt
op_go:
	lw   $t8, reg_d
	li   $t9, 17
	sub  $a0, $t9, $t8                 # rs = TR(d-2) = 17 - d
	addi $a1, $a0, -1                  # rt = TR(d-1) = 16 - d
	move $a2, $a0                      # rd = TR(d-2)
	jal  enc_r
	move $a0, $v0
	jal  emit
	lw   $t8, reg_d
	addi $t8, $t8, -1                  # d--
	sw   $t8, reg_d
	lw   $ra, 0($sp)
	addi $sp, $sp, 4
	jr   $ra

# gen_end: $a0 = k. Sinh sw TR(0), 4k($a0) ; add $v0,TR(0),$zero ; jr $ra
gen_end:
	addi $sp, $sp, -4
	sw   $ra, 0($sp)
	sll  $a3, $a0, 2                   # immediate = 4k
	li   $a0, 43                       # op sw
	li   $a1, 4                        # rs = $a0
	li   $a2, 15                       # rt = TR(0) = $t7
	jal  enc_i
	move $a0, $v0
	jal  emit
	li   $a0, 15                       # add $v0, TR(0), $zero
	li   $a1, 0
	li   $a2, 2
	li   $a3, 0x20
	jal  enc_r
	move $a0, $v0
	jal  emit
	li   $a0, 31                       # jr $ra
	li   $a1, 0
	li   $a2, 0
	li   $a3, 0x08
	jal  enc_r
	move $a0, $v0
	jal  emit
	lw   $ra, 0($sp)
	addi $sp, $sp, 4
	jr   $ra