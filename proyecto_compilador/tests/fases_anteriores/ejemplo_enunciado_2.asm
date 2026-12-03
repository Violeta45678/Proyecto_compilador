.data
.align 3
g_var_0: .space 8
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
.align 3
dbl1: .double 0.15
__noret_calcularImpuesto: .asciiz "[ERROR DE EJECUCION] La funcion 'calcularImpuesto' termino sin retornar un valor"
str1: .asciiz "Total: "
str2: .asciiz "con impuesto"
.align 3
dbl2: .double 0.1
__noret_main: .asciiz "[ERROR DE EJECUCION] La funcion 'main' termino sin retornar un valor"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # tasa = 0.15
    la $t9, dbl1
    l.d $f0, 0($t9)
    la $t9, g_var_0
    s.d $f0, 0($t9)
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func calcularImpuesto(monto):
f_calcularImpuesto:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -16
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t1 = monto
    l.d $f0, 16($fp)
    s.d $f0, -8($fp)
    # .t2 = .t1 * tasa
    l.d $f0, -8($fp)
    la $t9, g_var_0
    l.d $f2, 0($t9)
    mul.d $f0, $f0, $f2
    s.d $f0, -16($fp)
    # return .t2
    l.d $f0, -16($fp)
    j __ret_calcularImpuesto
    # end_func
    la $a0, __noret_calcularImpuesto
    j __error
__ret_calcularImpuesto:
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
    addi $sp, $sp, -184
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # cantidad = 3
    li $t0, 3
    sw $t0, -8($fp)
    # .t3 = (float) 25
    li $t0, 25
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -16($fp)
    # precio = .t3
    l.d $f0, -16($fp)
    s.d $f0, -24($fp)
    # .t4 = precio
    l.d $f0, -24($fp)
    s.d $f0, -32($fp)
    # .t5 = (float) cantidad
    lw $t0, -8($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -40($fp)
    # .t6 = .t4 * .t5
    l.d $f0, -32($fp)
    l.d $f2, -40($fp)
    mul.d $f0, $f0, $f2
    s.d $f0, -48($fp)
    # total = .t6
    l.d $f0, -48($fp)
    s.d $f0, -56($fp)
    # .t7 = "Total: " + "con impuesto"
    la $a0, str1
    la $a1, str2
    jal __concat
    sw $v0, -64($fp)
    # mensaje = .t7
    lw $t0, -64($fp)
    sw $t0, -72($fp)
    # .t8 = total
    l.d $f0, -56($fp)
    s.d $f0, -80($fp)
    # .t9 = (float) 50
    li $t0, 50
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -88($fp)
    # .t10 = .t8 > .t9
    l.d $f0, -80($fp)
    l.d $f2, -88($fp)
    li $t0, 1
    c.lt.d $f2, $f0
    bc1t __cmp1
    li $t0, 0
__cmp1:
    sw $t0, -96($fp)
    # if_false .t10 goto L1
    lw $t0, -96($fp)
    beq $t0, $zero, L1
    # .t11 = total
    l.d $f0, -56($fp)
    s.d $f0, -104($fp)
    # .t12 = .t11 * 0.1
    l.d $f0, -104($fp)
    la $t9, dbl2
    l.d $f2, 0($t9)
    mul.d $f0, $f0, $f2
    s.d $f0, -112($fp)
    # descuento = .t12
    l.d $f0, -112($fp)
    s.d $f0, -120($fp)
    # .t13 = total
    l.d $f0, -56($fp)
    s.d $f0, -128($fp)
    # .t14 = .t13 - descuento
    l.d $f0, -128($fp)
    l.d $f2, -120($fp)
    sub.d $f0, $f0, $f2
    s.d $f0, -136($fp)
    # total = .t14
    l.d $f0, -136($fp)
    s.d $f0, -56($fp)
    # L1:
L1:
    # .t15 = total
    l.d $f0, -56($fp)
    s.d $f0, -144($fp)
    # .t16 = total
    l.d $f0, -56($fp)
    s.d $f0, -152($fp)
    # param .t16
    addi $sp, $sp, -8
    l.d $f0, -152($fp)
    s.d $f0, 0($sp)
    # .t17 = call calcularImpuesto, 1
    jal f_calcularImpuesto
    addi $sp, $sp, 8           # saca los argumentos
    s.d $f0, -160($fp)
    # .t18 = .t15 + .t17
    l.d $f0, -144($fp)
    l.d $f2, -160($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -168($fp)
    # total = .t18
    l.d $f0, -168($fp)
    s.d $f0, -56($fp)
    # .t19 = mensaje
    lw $t0, -72($fp)
    sw $t0, -176($fp)
    # .t20 = total
    l.d $f0, -56($fp)
    s.d $f0, -184($fp)
    # param .t19
    addi $sp, $sp, -8
    lw $t0, -176($fp)
    sw $t0, 0($sp)
    # param .t20
    addi $sp, $sp, -8
    l.d $f0, -184($fp)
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
    # return 0
    li $v0, 0
    j __ret_main
    # end_func
    la $a0, __noret_main
    j __error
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
