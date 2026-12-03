.data
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func main():
f_main:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -176
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # i = 0
    li $t0, 0
    sw $t0, -8($fp)
    # total = 0
    li $t0, 0
    sw $t0, -16($fp)
    # L1:
L1:
    # .t1 = i
    lw $t0, -8($fp)
    sw $t0, -24($fp)
    # .t2 = .t1 < 10
    lw $t0, -24($fp)
    li $t1, 10
    slt $t0, $t0, $t1
    sw $t0, -32($fp)
    # if_false .t2 goto L2
    lw $t0, -32($fp)
    beq $t0, $zero, L2
    # .t3 = i
    lw $t0, -8($fp)
    sw $t0, -40($fp)
    # .t4 = .t3 == 5
    lw $t0, -40($fp)
    li $t1, 5
    seq $t0, $t0, $t1
    sw $t0, -48($fp)
    # if_false .t4 goto L3
    lw $t0, -48($fp)
    beq $t0, $zero, L3
    # .t5 = total
    lw $t0, -16($fp)
    sw $t0, -56($fp)
    # .t6 = .t5 + 100
    lw $t0, -56($fp)
    li $t1, 100
    add $t0, $t0, $t1
    sw $t0, -64($fp)
    # total = .t6
    lw $t0, -64($fp)
    sw $t0, -16($fp)
    # goto L4
    j L4
    # L3:
L3:
    # .t7 = i
    lw $t0, -8($fp)
    sw $t0, -72($fp)
    # .t8 = .t7 > 5
    lw $t0, -72($fp)
    li $t1, 5
    sgt $t0, $t0, $t1
    sw $t0, -80($fp)
    # if_false .t8 goto L5
    lw $t0, -80($fp)
    beq $t0, $zero, L5
    # .t9 = total
    lw $t0, -16($fp)
    sw $t0, -88($fp)
    # .t10 = .t9 - 1
    lw $t0, -88($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -96($fp)
    # total = .t10
    lw $t0, -96($fp)
    sw $t0, -16($fp)
    # goto L6
    j L6
    # L5:
L5:
    # .t11 = total
    lw $t0, -16($fp)
    sw $t0, -104($fp)
    # .t12 = .t11 + i
    lw $t0, -104($fp)
    lw $t1, -8($fp)
    add $t0, $t0, $t1
    sw $t0, -112($fp)
    # total = .t12
    lw $t0, -112($fp)
    sw $t0, -16($fp)
    # L6:
L6:
    # L4:
L4:
    # .t13 = i
    lw $t0, -8($fp)
    sw $t0, -120($fp)
    # .t14 = .t13 + 1
    lw $t0, -120($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -128($fp)
    # i = .t14
    lw $t0, -128($fp)
    sw $t0, -8($fp)
    # goto L1
    j L1
    # L2:
L2:
    # j = 10
    li $t0, 10
    sw $t0, -136($fp)
    # L7:
L7:
    # .t15 = j
    lw $t0, -136($fp)
    sw $t0, -144($fp)
    # .t16 = .t15 >= 0
    lw $t0, -144($fp)
    li $t1, 0
    sge $t0, $t0, $t1
    sw $t0, -152($fp)
    # if_false .t16 goto L8
    lw $t0, -152($fp)
    beq $t0, $zero, L8
    # L9:
L9:
    # goto L9
    j L9
    # L10:
L10:
    # .t17 = j
    lw $t0, -136($fp)
    sw $t0, -160($fp)
    # .t18 = .t17 - 2
    lw $t0, -160($fp)
    li $t1, 2
    sub $t0, $t0, $t1
    sw $t0, -168($fp)
    # j = .t18
    lw $t0, -168($fp)
    sw $t0, -136($fp)
    # goto L7
    j L7
    # L8:
L8:
    # bloqueInterno = 0
    li $t0, 0
    sw $t0, -176($fp)
    # return
    j __ret_main
    # end_func
__ret_main:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra

# ======================= RUNTIME =======================
# __concat: $a0 = s1, $a1 = s2  ->  $v0 = nueva cadena s1 + s2 (memoria con sbrk)
__concat:
    move $t4, $a0
    move $t5, $a1
    li $t6, 0
    move $t0, $t4
__cc_len1:
    lb $t1, 0($t0)
    beqz $t1, __cc_len2s
    addi $t6, $t6, 1
    addi $t0, $t0, 1
    j __cc_len1
__cc_len2s:
    move $t0, $t5
__cc_len2:
    lb $t1, 0($t0)
    beqz $t1, __cc_alloc
    addi $t6, $t6, 1
    addi $t0, $t0, 1
    j __cc_len2
__cc_alloc:
    addi $a0, $t6, 1
    li $v0, 9
    syscall
    move $t7, $v0
    move $t0, $v0
__cc_cp1:
    lb $t1, 0($t4)
    beqz $t1, __cc_cp2
    sb $t1, 0($t0)
    addi $t0, $t0, 1
    addi $t4, $t4, 1
    j __cc_cp1
__cc_cp2:
    lb $t1, 0($t5)
    sb $t1, 0($t0)
    beqz $t1, __cc_done
    addi $t0, $t0, 1
    addi $t5, $t5, 1
    j __cc_cp2
__cc_done:
    move $v0, $t7
    jr $ra

# __strequal: $a0, $a1  ->  $v0 = 1 si son iguales, 0 si no
__strequal:
    lb $t0, 0($a0)
    lb $t1, 0($a1)
    bne $t0, $t1, __se_no
    beqz $t0, __se_yes
    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j __strequal
__se_yes:
    li $v0, 1
    jr $ra
__se_no:
    li $v0, 0
    jr $ra

# Errores de ejecución: imprimen el mensaje y terminan el programa.
__err_div:
    la $a0, __err_div_msg
    j __error
__err_stack:
    la $a0, __err_stack_msg
    j __error
__error:
    li $v0, 4
    syscall
    li $a0, 10
    li $v0, 11
    syscall
    li $v0, 10
    syscall
