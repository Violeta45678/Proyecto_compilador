.data
.align 3
g_var_0: .space 8
.align 3
g_var_1: .space 8
.align 3
g_var_2: .space 8
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
.align 3
dbl1: .double 0.15
str1: .asciiz "Hola, "
str2: .asciiz "mundo"
__noret_factorial: .asciiz "[ERROR DE EJECUCION] La funcion 'factorial' termino sin retornar un valor"
__noret_aplicarTasa: .asciiz "[ERROR DE EJECUCION] La funcion 'aplicarTasa' termino sin retornar un valor"
str3: .asciiz " "
__noret_unir: .asciiz "[ERROR DE EJECUCION] La funcion 'unir' termino sin retornar un valor"
str4: .asciiz "GestiónYa"
__noret_main: .asciiz "[ERROR DE EJECUCION] La funcion 'main' termino sin retornar un valor"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # limite = 10
    addi $sp, $sp, -8   # temporales del codigo global
    li $t0, 10
    la $t9, g_var_0
    sw $t0, 0($t9)
    # tasa = 0.15
    la $t9, dbl1
    l.d $f0, 0($t9)
    la $t9, g_var_1
    s.d $f0, 0($t9)
    # .t1 = "Hola, " + "mundo"
    la $a0, str1
    la $a1, str2
    jal __concat
    sw $v0, -8($fp)
    # saludo = .t1
    lw $t0, -8($fp)
    la $t9, g_var_2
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
    # .t2 = n
    lw $t0, 16($fp)
    sw $t0, -8($fp)
    # .t3 = .t2 <= 1
    lw $t0, -8($fp)
    li $t1, 1
    sle $t0, $t0, $t1
    sw $t0, -16($fp)
    # if_false .t3 goto L1
    lw $t0, -16($fp)
    beq $t0, $zero, L1
    # return 1
    li $v0, 1
    j __ret_factorial
    # L1:
L1:
    # .t4 = n
    lw $t0, 16($fp)
    sw $t0, -24($fp)
    # .t5 = n
    lw $t0, 16($fp)
    sw $t0, -32($fp)
    # .t6 = .t5 - 1
    lw $t0, -32($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -40($fp)
    # param .t6
    addi $sp, $sp, -8
    lw $t0, -40($fp)
    sw $t0, 0($sp)
    # .t7 = call factorial, 1
    jal f_factorial
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -48($fp)
    # .t8 = .t4 * .t7
    lw $t0, -24($fp)
    lw $t1, -48($fp)
    mul $t0, $t0, $t1
    sw $t0, -56($fp)
    # return .t8
    lw $v0, -56($fp)
    j __ret_factorial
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
    # func aplicarTasa(monto, veces):
f_aplicarTasa:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -80
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # resultado = monto
    l.d $f0, 24($fp)
    s.d $f0, -8($fp)
    # i = 0
    li $t0, 0
    sw $t0, -16($fp)
    # L2:
L2:
    # .t9 = i
    lw $t0, -16($fp)
    sw $t0, -24($fp)
    # .t10 = .t9 < veces
    lw $t0, -24($fp)
    lw $t1, 16($fp)
    slt $t0, $t0, $t1
    sw $t0, -32($fp)
    # if_false .t10 goto L3
    lw $t0, -32($fp)
    beq $t0, $zero, L3
    # .t11 = resultado
    l.d $f0, -8($fp)
    s.d $f0, -40($fp)
    # .t12 = resultado
    l.d $f0, -8($fp)
    s.d $f0, -48($fp)
    # .t13 = .t12 * tasa
    l.d $f0, -48($fp)
    la $t9, g_var_1
    l.d $f2, 0($t9)
    mul.d $f0, $f0, $f2
    s.d $f0, -56($fp)
    # .t14 = .t11 + .t13
    l.d $f0, -40($fp)
    l.d $f2, -56($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -64($fp)
    # resultado = .t14
    l.d $f0, -64($fp)
    s.d $f0, -8($fp)
    # .t15 = i
    lw $t0, -16($fp)
    sw $t0, -72($fp)
    # .t16 = .t15 + 1
    lw $t0, -72($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -80($fp)
    # i = .t16
    lw $t0, -80($fp)
    sw $t0, -16($fp)
    # goto L2
    j L2
    # L3:
L3:
    # return resultado
    l.d $f0, -8($fp)
    j __ret_aplicarTasa
    # end_func
    la $a0, __noret_aplicarTasa
    j __error
__ret_aplicarTasa:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func unir(a, b):
f_unir:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -24
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t17 = a
    lw $t0, 24($fp)
    sw $t0, -8($fp)
    # .t18 = .t17 + " "
    lw $a0, -8($fp)
    la $a1, str3
    jal __concat
    sw $v0, -16($fp)
    # .t19 = .t18 + b
    lw $a0, -16($fp)
    lw $a1, 16($fp)
    jal __concat
    sw $v0, -24($fp)
    # return .t19
    lw $v0, -24($fp)
    j __ret_unir
    # end_func
    la $a0, __noret_unir
    j __error
__ret_unir:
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
    addi $sp, $sp, -256
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # limite.1 = 3
    li $t0, 3
    sw $t0, -8($fp)
    # .t20 = (float) 25
    li $t0, 25
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -16($fp)
    # precio = .t20
    l.d $f0, -16($fp)
    s.d $f0, -24($fp)
    # .t21 = precio
    l.d $f0, -24($fp)
    s.d $f0, -32($fp)
    # .t22 = (float) limite.1
    lw $t0, -8($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -40($fp)
    # .t23 = .t21 * .t22
    l.d $f0, -32($fp)
    l.d $f2, -40($fp)
    mul.d $f0, $f0, $f2
    s.d $f0, -48($fp)
    # total = .t23
    l.d $f0, -48($fp)
    s.d $f0, -56($fp)
    # .t24 = saludo
    la $t9, g_var_2
    lw $t0, 0($t9)
    sw $t0, -64($fp)
    # param .t24
    addi $sp, $sp, -8
    lw $t0, -64($fp)
    sw $t0, 0($sp)
    # param "GestiónYa"
    addi $sp, $sp, -8
    la $t0, str4
    sw $t0, 0($sp)
    # .t25 = call unir, 2
    jal f_unir
    addi $sp, $sp, 16           # saca los argumentos
    sw $v0, -72($fp)
    # mensaje = .t25
    lw $t0, -72($fp)
    sw $t0, -80($fp)
    # .t26 = mensaje
    lw $t0, -80($fp)
    sw $t0, -88($fp)
    # .t27 = .t26 == saludo
    lw $a0, -88($fp)
    la $t9, g_var_2
    lw $a1, 0($t9)
    jal __strequal
    sw $v0, -96($fp)
    # if_false .t27 goto L4
    lw $t0, -96($fp)
    beq $t0, $zero, L4
    # limite.2 = 99
    li $t0, 99
    sw $t0, -104($fp)
    # .t28 = total
    l.d $f0, -56($fp)
    s.d $f0, -112($fp)
    # .t29 = (float) limite.2
    lw $t0, -104($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -120($fp)
    # .t30 = .t28 + .t29
    l.d $f0, -112($fp)
    l.d $f2, -120($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -128($fp)
    # total = .t30
    l.d $f0, -128($fp)
    s.d $f0, -56($fp)
    # goto L5
    j L5
    # L4:
L4:
    # .t31 = total
    l.d $f0, -56($fp)
    s.d $f0, -136($fp)
    # .t32 = (float) 1
    li $t0, 1
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -144($fp)
    # .t33 = .t31 - .t32
    l.d $f0, -136($fp)
    l.d $f2, -144($fp)
    sub.d $f0, $f0, $f2
    s.d $f0, -152($fp)
    # total = .t33
    l.d $f0, -152($fp)
    s.d $f0, -56($fp)
    # L5:
L5:
    # L6:
L6:
    # .t34 = limite.1
    lw $t0, -8($fp)
    sw $t0, -160($fp)
    # .t35 = .t34 > 0
    lw $t0, -160($fp)
    li $t1, 0
    sgt $t0, $t0, $t1
    sw $t0, -168($fp)
    # if_false .t35 goto L7
    lw $t0, -168($fp)
    beq $t0, $zero, L7
    # .t36 = limite.1
    lw $t0, -8($fp)
    sw $t0, -176($fp)
    # .t37 = .t36 - 1
    lw $t0, -176($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -184($fp)
    # limite.1 = .t37
    lw $t0, -184($fp)
    sw $t0, -8($fp)
    # goto L6
    j L6
    # L7:
L7:
    # .t38 = total
    l.d $f0, -56($fp)
    s.d $f0, -192($fp)
    # param 3
    addi $sp, $sp, -8
    li $t0, 3
    sw $t0, 0($sp)
    # .t39 = call factorial, 1
    jal f_factorial
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -200($fp)
    # param .t38
    addi $sp, $sp, -8
    l.d $f0, -192($fp)
    s.d $f0, 0($sp)
    # param .t39
    addi $sp, $sp, -8
    lw $t0, -200($fp)
    sw $t0, 0($sp)
    # .t40 = call aplicarTasa, 2
    jal f_aplicarTasa
    addi $sp, $sp, 16           # saca los argumentos
    s.d $f0, -208($fp)
    # total = .t40
    l.d $f0, -208($fp)
    s.d $f0, -56($fp)
    # .t41 = total
    l.d $f0, -56($fp)
    s.d $f0, -216($fp)
    # .t42 = (float) 50
    li $t0, 50
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -224($fp)
    # .t43 = .t41 > .t42
    l.d $f0, -216($fp)
    l.d $f2, -224($fp)
    li $t0, 1
    c.lt.d $f2, $f0
    bc1t __cmp1
    li $t0, 0
__cmp1:
    sw $t0, -232($fp)
    # if_false .t43 goto L8
    lw $t0, -232($fp)
    beq $t0, $zero, L8
    # .t44 = mensaje
    lw $t0, -80($fp)
    sw $t0, -240($fp)
    # .t45 = total
    l.d $f0, -56($fp)
    s.d $f0, -248($fp)
    # .t46 = limite.1
    lw $t0, -8($fp)
    sw $t0, -256($fp)
    # param .t44
    addi $sp, $sp, -8
    lw $t0, -240($fp)
    sw $t0, 0($sp)
    # param .t45
    addi $sp, $sp, -8
    l.d $f0, -248($fp)
    s.d $f0, 0($sp)
    # param .t46
    addi $sp, $sp, -8
    lw $t0, -256($fp)
    sw $t0, 0($sp)
    # call imprimir, 3
    lw $a0, 16($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 8($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 0($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 24           # saca los argumentos
    # L8:
L8:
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
