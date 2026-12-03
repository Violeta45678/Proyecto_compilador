.data
.align 3
g_var_0: .space 8
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
str1: .asciiz "Hola mundo"
__noret_max: .asciiz "[ERROR DE EJECUCION] La funcion 'max' termino sin retornar un valor"
.align 3
dbl1: .double 3.0
.align 3
dbl2: .double 0.0
__noret_promedio: .asciiz "[ERROR DE EJECUCION] La funcion 'promedio' termino sin retornar un valor"
__noret_fib: .asciiz "[ERROR DE EJECUCION] La funcion 'fib' termino sin retornar un valor"
.align 3
dbl3: .double 1.5
.align 3
dbl4: .double 2.0

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # saludo = "Hola mundo"
    la $t0, str1
    la $t9, g_var_0
    sw $t0, 0($t9)
    # halt
    li $v0, 10
    syscall
    # func max(a, b):
f_max:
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
    # .t1 = a
    lw $t0, 24($fp)
    sw $t0, -8($fp)
    # .t2 = .t1 > b
    lw $t0, -8($fp)
    lw $t1, 16($fp)
    sgt $t0, $t0, $t1
    sw $t0, -16($fp)
    # if_false .t2 goto L1
    lw $t0, -16($fp)
    beq $t0, $zero, L1
    # return a
    lw $v0, 24($fp)
    j __ret_max
    # L1:
L1:
    # return b
    lw $v0, 16($fp)
    j __ret_max
    # end_func
    la $a0, __noret_max
    j __error
__ret_max:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func promedio(x, y, z):
f_promedio:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -32
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t3 = x
    l.d $f0, 32($fp)
    s.d $f0, -8($fp)
    # .t4 = .t3 + y
    l.d $f0, -8($fp)
    l.d $f2, 24($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -16($fp)
    # .t5 = .t4 + z
    l.d $f0, -16($fp)
    l.d $f2, 16($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -24($fp)
    # .t6 = .t5 / 3.0
    l.d $f0, -24($fp)
    la $t9, dbl1
    l.d $f2, 0($t9)
    la $t9, dbl2
    l.d $f4, 0($t9)
    c.eq.d $f2, $f4
    bc1t __err_div
    div.d $f0, $f0, $f2
    s.d $f0, -32($fp)
    # return .t6
    l.d $f0, -32($fp)
    j __ret_promedio
    # end_func
    la $a0, __noret_promedio
    j __error
__ret_promedio:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func fib(n):
f_fib:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -72
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t7 = n
    lw $t0, 16($fp)
    sw $t0, -8($fp)
    # .t8 = .t7 <= 1
    lw $t0, -8($fp)
    li $t1, 1
    sle $t0, $t0, $t1
    sw $t0, -16($fp)
    # if_false .t8 goto L2
    lw $t0, -16($fp)
    beq $t0, $zero, L2
    # return n
    lw $v0, 16($fp)
    j __ret_fib
    # L2:
L2:
    # .t9 = n
    lw $t0, 16($fp)
    sw $t0, -24($fp)
    # .t10 = .t9 - 1
    lw $t0, -24($fp)
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, -32($fp)
    # param .t10
    addi $sp, $sp, -8
    lw $t0, -32($fp)
    sw $t0, 0($sp)
    # .t11 = call fib, 1
    jal f_fib
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -40($fp)
    # .t12 = n
    lw $t0, 16($fp)
    sw $t0, -48($fp)
    # .t13 = .t12 - 2
    lw $t0, -48($fp)
    li $t1, 2
    sub $t0, $t0, $t1
    sw $t0, -56($fp)
    # param .t13
    addi $sp, $sp, -8
    lw $t0, -56($fp)
    sw $t0, 0($sp)
    # .t14 = call fib, 1
    jal f_fib
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -64($fp)
    # .t15 = .t11 + .t14
    lw $t0, -40($fp)
    lw $t1, -64($fp)
    add $t0, $t0, $t1
    sw $t0, -72($fp)
    # return .t15
    lw $v0, -72($fp)
    j __ret_fib
    # end_func
    la $a0, __noret_fib
    j __error
__ret_fib:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func imprimirTodo():
f_imprimirTodo:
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
    # .t16 = saludo
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -8($fp)
    # param .t16
    addi $sp, $sp, -8
    lw $t0, -8($fp)
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # param 5
    addi $sp, $sp, -8
    li $t0, 5
    sw $t0, 0($sp)
    # .t17 = call fib, 1
    jal f_fib
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -16($fp)
    # param 3
    addi $sp, $sp, -8
    li $t0, 3
    sw $t0, 0($sp)
    # param 4
    addi $sp, $sp, -8
    li $t0, 4
    sw $t0, 0($sp)
    # .t18 = call max, 2
    jal f_max
    addi $sp, $sp, 16           # saca los argumentos
    sw $v0, -24($fp)
    # param .t17
    addi $sp, $sp, -8
    lw $t0, -16($fp)
    sw $t0, 0($sp)
    # param .t18
    addi $sp, $sp, -8
    lw $t0, -24($fp)
    sw $t0, 0($sp)
    # .t19 = call max, 2
    jal f_max
    addi $sp, $sp, 16           # saca los argumentos
    sw $v0, -32($fp)
    # param .t19
    addi $sp, $sp, -8
    lw $t0, -32($fp)
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # param 1
    addi $sp, $sp, -8
    li $t0, 1
    sw $t0, 0($sp)
    # param 2
    addi $sp, $sp, -8
    li $t0, 2
    sw $t0, 0($sp)
    # .t20 = call max, 2
    jal f_max
    addi $sp, $sp, 16           # saca los argumentos
    sw $v0, -40($fp)
    # .t21 = (float) .t20
    lw $t0, -40($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -48($fp)
    # param 1.5
    addi $sp, $sp, -8
    la $t9, dbl3
    l.d $f0, 0($t9)
    s.d $f0, 0($sp)
    # param 2.0
    addi $sp, $sp, -8
    la $t9, dbl4
    l.d $f0, 0($t9)
    s.d $f0, 0($sp)
    # param .t21
    addi $sp, $sp, -8
    l.d $f0, -48($fp)
    s.d $f0, 0($sp)
    # .t22 = call promedio, 3
    jal f_promedio
    addi $sp, $sp, 24           # saca los argumentos
    s.d $f0, -56($fp)
    # param .t22
    addi $sp, $sp, -8
    l.d $f0, -56($fp)
    s.d $f0, 0($sp)
    # call imprimir, 1
    l.d $f12, 0($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # end_func
__ret_imprimirTodo:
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
