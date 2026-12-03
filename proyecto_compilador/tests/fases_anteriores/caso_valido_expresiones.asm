.data
.align 3
g_var_0: .space 8
.align 3
g_var_1: .space 8
.align 3
g_var_2: .space 8
.align 3
g_var_3: .space 8
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
.align 3
dbl1: .double 0.0
.align 3
dbl2: .double 2.5
.align 3
dbl3: .double 1.0

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # a = 2
    addi $sp, $sp, -184   # temporales del codigo global
    li $t0, 2
    la $t9, g_var_0
    sw $t0, 0($t9)
    # b = 3
    li $t0, 3
    la $t9, g_var_1
    sw $t0, 0($t9)
    # c = 0
    li $t0, 0
    la $t9, g_var_2
    sw $t0, 0($t9)
    # r = 0.0
    la $t9, dbl1
    l.d $f0, 0($t9)
    la $t9, g_var_3
    s.d $f0, 0($t9)
    # .t1 = a
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -8($fp)
    # .t2 = b
    la $t9, g_var_1
    lw $t0, 0($t9)
    sw $t0, -16($fp)
    # .t3 = .t2 * 4
    lw $t0, -16($fp)
    li $t1, 4
    mul $t0, $t0, $t1
    sw $t0, -24($fp)
    # .t4 = .t1 + .t3
    lw $t0, -8($fp)
    lw $t1, -24($fp)
    add $t0, $t0, $t1
    sw $t0, -32($fp)
    # c = .t4
    lw $t0, -32($fp)
    la $t9, g_var_2
    sw $t0, 0($t9)
    # .t5 = a
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -40($fp)
    # .t6 = .t5 + b
    lw $t0, -40($fp)
    la $t9, g_var_1
    lw $t1, 0($t9)
    add $t0, $t0, $t1
    sw $t0, -48($fp)
    # .t7 = .t6 * 4
    lw $t0, -48($fp)
    li $t1, 4
    mul $t0, $t0, $t1
    sw $t0, -56($fp)
    # c = .t7
    lw $t0, -56($fp)
    la $t9, g_var_2
    sw $t0, 0($t9)
    # .t8 = a
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -64($fp)
    # .t9 = .t8 - b
    lw $t0, -64($fp)
    la $t9, g_var_1
    lw $t1, 0($t9)
    sub $t0, $t0, $t1
    sw $t0, -72($fp)
    # .t10 = .t9 - 1
    lw $t0, -72($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -80($fp)
    # c = .t10
    lw $t0, -80($fp)
    la $t9, g_var_2
    sw $t0, 0($t9)
    # c = 0
    li $t0, 0
    la $t9, g_var_2
    sw $t0, 0($t9)
    # b = c
    la $t9, g_var_2
    lw $t0, 0($t9)
    la $t9, g_var_1
    sw $t0, 0($t9)
    # a = b
    la $t9, g_var_1
    lw $t0, 0($t9)
    la $t9, g_var_0
    sw $t0, 0($t9)
    # .t11 = -a
    la $t9, g_var_0
    lw $t0, 0($t9)
    neg $t0, $t0
    sw $t0, -88($fp)
    # .t12 = b
    la $t9, g_var_1
    lw $t0, 0($t9)
    sw $t0, -96($fp)
    # .t13 = (float) .t12
    lw $t0, -96($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -104($fp)
    # .t14 = .t13 * 2.5
    l.d $f0, -104($fp)
    la $t9, dbl2
    l.d $f2, 0($t9)
    mul.d $f0, $f0, $f2
    s.d $f0, -112($fp)
    # .t15 = -.t14
    l.d $f0, -112($fp)
    neg.d $f0, $f0
    s.d $f0, -120($fp)
    # .t16 = .t15 / 1.0
    l.d $f0, -120($fp)
    la $t9, dbl3
    l.d $f2, 0($t9)
    la $t9, dbl1
    l.d $f4, 0($t9)
    c.eq.d $f2, $f4
    bc1t __err_div
    div.d $f0, $f0, $f2
    s.d $f0, -128($fp)
    # .t17 = (float) .t11
    lw $t0, -88($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -136($fp)
    # .t18 = .t17 + .t16
    l.d $f0, -136($fp)
    l.d $f2, -128($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -144($fp)
    # r = .t18
    l.d $f0, -144($fp)
    la $t9, g_var_3
    s.d $f0, 0($t9)
    # .t19 = a
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -152($fp)
    # .t20 = .t19 < b
    lw $t0, -152($fp)
    la $t9, g_var_1
    lw $t1, 0($t9)
    slt $t0, $t0, $t1
    sw $t0, -160($fp)
    # .t21 = b
    la $t9, g_var_1
    lw $t0, 0($t9)
    sw $t0, -168($fp)
    # .t22 = .t21 > a
    lw $t0, -168($fp)
    la $t9, g_var_0
    lw $t1, 0($t9)
    sgt $t0, $t0, $t1
    sw $t0, -176($fp)
    # .t23 = .t20 == .t22
    lw $t0, -160($fp)
    lw $t1, -176($fp)
    seq $t0, $t0, $t1
    sw $t0, -184($fp)
    # c = .t23
    lw $t0, -184($fp)
    la $t9, g_var_2
    sw $t0, 0($t9)
    # halt
    li $v0, 10
    syscall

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
