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
dbl1: .double 0.5
.align 3
dbl2: .double 0.0
str1: .asciiz "Resultado: "
__noret_factorial: .asciiz "[ERROR DE EJECUCION] La funcion 'factorial' termino sin retornar un valor"
__noret_sumaPares: .asciiz "[ERROR DE EJECUCION] La funcion 'sumaPares' termino sin retornar un valor"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # limite = 10
    li $t0, 10
    la $t9, g_var_0
    sw $t0, 0($t9)
    # tasa = 0.5
    la $t9, dbl1
    l.d $f0, 0($t9)
    la $t9, g_var_1
    s.d $f0, 0($t9)
    # total = 0.0
    la $t9, dbl2
    l.d $f0, 0($t9)
    la $t9, g_var_2
    s.d $f0, 0($t9)
    # mensaje = "Resultado: "
    la $t0, str1
    la $t9, g_var_3
    sw $t0, 0($t9)
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func factorial(n):
f_factorial:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -56
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t1 = n
    lw $t0, 16($fp)
    sw $t0, -8($fp)
    # .t2 = .t1 <= 1
    lw $t0, -8($fp)
    li $t1, 1
    sle $t0, $t0, $t1
    sw $t0, -16($fp)
    # if_false .t2 goto L1
    lw $t0, -16($fp)
    beq $t0, $zero, L1
    # return 1
    li $v0, 1
    j __ret_factorial
    # goto L2
    j L2
    # L1:
L1:
    # .t3 = n
    lw $t0, 16($fp)
    sw $t0, -24($fp)
    # .t4 = n
    lw $t0, 16($fp)
    sw $t0, -32($fp)
    # .t5 = .t4 - 1
    lw $t0, -32($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -40($fp)
    # param .t5
    addi $sp, $sp, -8
    lw $t0, -40($fp)
    sw $t0, 0($sp)
    # .t6 = call factorial, 1
    jal f_factorial
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -48($fp)
    # .t7 = .t3 * .t6
    lw $t0, -24($fp)
    lw $t1, -48($fp)
    mul $t0, $t0, $t1
    sw $t0, -56($fp)
    # return .t7
    lw $v0, -56($fp)
    j __ret_factorial
    # L2:
L2:
    # end_func
    la $a0, __noret_factorial
    j __error
__ret_factorial:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func sumaPares(max):
f_sumaPares:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -112
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # suma = 0
    li $t0, 0
    sw $t0, -8($fp)
    # i = 0
    li $t0, 0
    sw $t0, -16($fp)
    # i = 0
    li $t0, 0
    sw $t0, -16($fp)
    # L3:
L3:
    # .t8 = i
    lw $t0, -16($fp)
    sw $t0, -24($fp)
    # .t9 = .t8 <= max
    lw $t0, -24($fp)
    lw $t1, 16($fp)
    sle $t0, $t0, $t1
    sw $t0, -32($fp)
    # if_false .t9 goto L4
    lw $t0, -32($fp)
    beq $t0, $zero, L4
    # .t10 = i
    lw $t0, -16($fp)
    sw $t0, -40($fp)
    # .t11 = i
    lw $t0, -16($fp)
    sw $t0, -48($fp)
    # .t12 = .t11 / 2
    lw $t0, -48($fp)
    li $t1, 2
    beq $t1, $zero, __err_div
    div $t0, $t1
    mflo $t0
    sw $t0, -56($fp)
    # .t13 = .t12 * 2
    lw $t0, -56($fp)
    li $t1, 2
    mul $t0, $t0, $t1
    sw $t0, -64($fp)
    # .t14 = .t10 - .t13
    lw $t0, -40($fp)
    lw $t1, -64($fp)
    sub $t0, $t0, $t1
    sw $t0, -72($fp)
    # .t15 = .t14 == 0
    lw $t0, -72($fp)
    li $t1, 0
    seq $t0, $t0, $t1
    sw $t0, -80($fp)
    # if_false .t15 goto L5
    lw $t0, -80($fp)
    beq $t0, $zero, L5
    # .t16 = suma
    lw $t0, -8($fp)
    sw $t0, -88($fp)
    # .t17 = .t16 + i
    lw $t0, -88($fp)
    lw $t1, -16($fp)
    add $t0, $t0, $t1
    sw $t0, -96($fp)
    # suma = .t17
    lw $t0, -96($fp)
    sw $t0, -8($fp)
    # L5:
L5:
    # .t18 = i
    lw $t0, -16($fp)
    sw $t0, -104($fp)
    # .t19 = .t18 + 1
    lw $t0, -104($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -112($fp)
    # i = .t19
    lw $t0, -112($fp)
    sw $t0, -16($fp)
    # goto L3
    j L3
    # L4:
L4:
    # return suma
    lw $v0, -8($fp)
    j __ret_sumaPares
    # end_func
    la $a0, __noret_sumaPares
    j __error
__ret_sumaPares:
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
    # param 5
    addi $sp, $sp, -8
    li $t0, 5
    sw $t0, 0($sp)
    # .t20 = call factorial, 1
    jal f_factorial
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -8($fp)
    # x = .t20
    lw $t0, -8($fp)
    sw $t0, -16($fp)
    # .t21 = limite
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -24($fp)
    # param .t21
    addi $sp, $sp, -8
    lw $t0, -24($fp)
    sw $t0, 0($sp)
    # .t22 = call sumaPares, 1
    jal f_sumaPares
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -32($fp)
    # y = .t22
    lw $t0, -32($fp)
    sw $t0, -40($fp)
    # .t23 = x
    lw $t0, -16($fp)
    sw $t0, -48($fp)
    # .t24 = .t23 + y
    lw $t0, -48($fp)
    lw $t1, -40($fp)
    add $t0, $t0, $t1
    sw $t0, -56($fp)
    # .t25 = (float) .t24
    lw $t0, -56($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -64($fp)
    # .t26 = .t25 * tasa
    l.d $f0, -64($fp)
    la $t9, g_var_1
    l.d $f2, 0($t9)
    mul.d $f0, $f0, $f2
    s.d $f0, -72($fp)
    # .t27 = -1
    li $t0, 1
    neg $t0, $t0
    sw $t0, -80($fp)
    # .t28 = (float) .t27
    lw $t0, -80($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -88($fp)
    # .t29 = .t26 - .t28
    l.d $f0, -72($fp)
    l.d $f2, -88($fp)
    sub.d $f0, $f0, $f2
    s.d $f0, -96($fp)
    # total = .t29
    l.d $f0, -96($fp)
    la $t9, g_var_2
    s.d $f0, 0($t9)
    # L6:
L6:
    # .t30 = x
    lw $t0, -16($fp)
    sw $t0, -104($fp)
    # .t31 = .t30 != 0
    lw $t0, -104($fp)
    li $t1, 0
    sne $t0, $t0, $t1
    sw $t0, -112($fp)
    # if_false .t31 goto L7
    lw $t0, -112($fp)
    beq $t0, $zero, L7
    # .t32 = x
    lw $t0, -16($fp)
    sw $t0, -120($fp)
    # .t33 = .t32 - 1
    lw $t0, -120($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -128($fp)
    # x = .t33
    lw $t0, -128($fp)
    sw $t0, -16($fp)
    # goto L6
    j L6
    # L7:
L7:
    # k = 0
    li $t0, 0
    sw $t0, -136($fp)
    # L8:
L8:
    # .t34 = k
    lw $t0, -136($fp)
    sw $t0, -144($fp)
    # .t35 = .t34 < 3
    lw $t0, -144($fp)
    li $t1, 3
    slt $t0, $t0, $t1
    sw $t0, -152($fp)
    # if_false .t35 goto L9
    lw $t0, -152($fp)
    beq $t0, $zero, L9
    # .t36 = k
    lw $t0, -136($fp)
    sw $t0, -160($fp)
    # .t37 = .t36 + 1
    lw $t0, -160($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -168($fp)
    # k = .t37
    lw $t0, -168($fp)
    sw $t0, -136($fp)
    # goto L8
    j L8
    # L9:
L9:
    # .t38 = mensaje
    la $t9, g_var_3
    lw $t0, 0($t9)
    sw $t0, -176($fp)
    # .t39 = total
    la $t9, g_var_2
    l.d $f0, 0($t9)
    s.d $f0, -184($fp)
    # param .t38
    addi $sp, $sp, -8
    lw $t0, -176($fp)
    sw $t0, 0($sp)
    # param .t39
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
