.data
.align 3
g_var_0: .space 8
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
.align 3
dbl1: .double 0.0
__noret_area: .asciiz "[ERROR DE EJECUCION] La funcion 'area' termino sin retornar un valor"
str1: .asciiz "grande"
str2: .asciiz "pequeña"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # limite = 4
    li $t0, 4
    la $t9, g_var_0
    sw $t0, 0($t9)
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func area(base, altura):
f_area:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -40
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t1 = base
    l.d $f0, 24($fp)
    s.d $f0, -8($fp)
    # .t2 = (float) altura
    lw $t0, 16($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -16($fp)
    # .t3 = .t1 * .t2
    l.d $f0, -8($fp)
    l.d $f2, -16($fp)
    mul.d $f0, $f0, $f2
    s.d $f0, -24($fp)
    # .t4 = (float) 2
    li $t0, 2
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -32($fp)
    # .t5 = .t3 / .t4
    l.d $f0, -24($fp)
    l.d $f2, -32($fp)
    la $t9, dbl1
    l.d $f4, 0($t9)
    c.eq.d $f2, $f4
    bc1t __err_div
    div.d $f0, $f0, $f2
    s.d $f0, -40($fp)
    # return .t5
    l.d $f0, -40($fp)
    j __ret_area
    # end_func
    la $a0, __noret_area
    j __error
__ret_area:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func main():
f_main:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -120
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # i = 0
    li $t0, 0
    sw $t0, -8($fp)
    # .t6 = (float) 0
    li $t0, 0
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -16($fp)
    # suma = .t6
    l.d $f0, -16($fp)
    s.d $f0, -24($fp)
    # L1:
L1:
    # .t7 = i
    lw $t0, -8($fp)
    sw $t0, -32($fp)
    # .t8 = .t7 < limite
    lw $t0, -32($fp)
    la $t9, g_var_0
    lw $t1, 0($t9)
    slt $t0, $t0, $t1
    sw $t0, -40($fp)
    # if_false .t8 goto L2
    lw $t0, -40($fp)
    beq $t0, $zero, L2
    # .t9 = suma
    l.d $f0, -24($fp)
    s.d $f0, -48($fp)
    # .t10 = (float) i
    lw $t0, -8($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -56($fp)
    # param .t10
    addi $sp, $sp, -8
    l.d $f0, -56($fp)
    s.d $f0, 0($sp)
    # param 4
    addi $sp, $sp, -8
    li $t0, 4
    sw $t0, 0($sp)
    # .t11 = call area, 2
    jal f_area
    addi $sp, $sp, 16           # saca los argumentos
    s.d $f0, -64($fp)
    # .t12 = .t9 + .t11
    l.d $f0, -48($fp)
    l.d $f2, -64($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -72($fp)
    # suma = .t12
    l.d $f0, -72($fp)
    s.d $f0, -24($fp)
    # .t13 = i
    lw $t0, -8($fp)
    sw $t0, -80($fp)
    # .t14 = .t13 + 1
    lw $t0, -80($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -88($fp)
    # i = .t14
    lw $t0, -88($fp)
    sw $t0, -8($fp)
    # goto L1
    j L1
    # L2:
L2:
    # .t15 = suma
    l.d $f0, -24($fp)
    s.d $f0, -96($fp)
    # .t16 = (float) 10
    li $t0, 10
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -104($fp)
    # .t17 = .t15 > .t16
    l.d $f0, -96($fp)
    l.d $f2, -104($fp)
    li $t0, 1
    c.lt.d $f2, $f0
    bc1t __cmp1
    li $t0, 0
__cmp1:
    sw $t0, -112($fp)
    # if_false .t17 goto L3
    lw $t0, -112($fp)
    beq $t0, $zero, L3
    # .t18 = suma
    l.d $f0, -24($fp)
    s.d $f0, -120($fp)
    # param "grande"
    addi $sp, $sp, -8
    la $t0, str1
    sw $t0, 0($sp)
    # param .t18
    addi $sp, $sp, -8
    l.d $f0, -120($fp)
    s.d $f0, 0($sp)
    # call imprimir, 2
    lw $a0, 8($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 0($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 16           # saca los argumentos
    # goto L4
    j L4
    # L3:
L3:
    # param "pequeña"
    addi $sp, $sp, -8
    la $t0, str2
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # L4:
L4:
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
