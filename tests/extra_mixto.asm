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
dbl1: .double 0.5
str1: .asciiz "Hola"
__noret_signo: .asciiz "[ERROR DE EJECUCION] La funcion 'signo' termino sin retornar un valor"
__noret_mitad: .asciiz "[ERROR DE EJECUCION] La funcion 'mitad' termino sin retornar un valor"
str2: .asciiz "interno"
str3: .asciiz "local"
str4: .asciiz "mundo"
.align 3
dbl2: .double 1.5
.align 3
dbl3: .double 0.0
str5: .asciiz ""
str6: .asciiz "defecto:"
.align 3
dbl4: .double 2.0
.align 3
dbl5: .double 2.5
str7: .asciiz "acum"

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # limite = 3
    li $t0, 3
    la $t9, g_var_0
    sw $t0, 0($t9)
    # tasa = 0.5
    la $t9, dbl1
    l.d $f0, 0($t9)
    la $t9, g_var_1
    s.d $f0, 0($t9)
    # saludo = "Hola"
    la $t0, str1
    la $t9, g_var_2
    sw $t0, 0($t9)
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func signo(x):
f_signo:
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
    # .t1 = x
    lw $t0, 16($fp)
    sw $t0, -8($fp)
    # .t2 = .t1 < 0
    lw $t0, -8($fp)
    li $t1, 0
    slt $t0, $t0, $t1
    sw $t0, -16($fp)
    # if_false .t2 goto L1
    lw $t0, -16($fp)
    beq $t0, $zero, L1
    # .t3 = -1
    li $t0, 1
    neg $t0, $t0
    sw $t0, -24($fp)
    # return .t3
    lw $v0, -24($fp)
    j __ret_signo
    # L1:
L1:
    # .t4 = x
    lw $t0, 16($fp)
    sw $t0, -32($fp)
    # .t5 = .t4 == 0
    lw $t0, -32($fp)
    li $t1, 0
    seq $t0, $t0, $t1
    sw $t0, -40($fp)
    # if_false .t5 goto L2
    lw $t0, -40($fp)
    beq $t0, $zero, L2
    # return 0
    li $v0, 0
    j __ret_signo
    # L2:
L2:
    # return 1
    li $v0, 1
    j __ret_signo
    # end_func
    la $a0, __noret_signo
    j __error
__ret_signo:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func mitad(x):
f_mitad:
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
    # .t6 = x
    lw $t0, 16($fp)
    sw $t0, -8($fp)
    # .t7 = (float) .t6
    lw $t0, -8($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -16($fp)
    # .t8 = .t7 * tasa
    l.d $f0, -16($fp)
    la $t9, g_var_1
    l.d $f2, 0($t9)
    mul.d $f0, $f0, $f2
    s.d $f0, -24($fp)
    # return .t8
    l.d $f0, -24($fp)
    j __ret_mitad
    # end_func
    la $a0, __noret_mitad
    j __error
__ret_mitad:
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
    addi $sp, $sp, -408
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # limite.1 = 10
    li $t0, 10
    sw $t0, -8($fp)
    # limite.2 = 20
    li $t0, 20
    sw $t0, -16($fp)
    # .t9 = limite.2
    lw $t0, -16($fp)
    sw $t0, -24($fp)
    # param "interno"
    addi $sp, $sp, -8
    la $t0, str2
    sw $t0, 0($sp)
    # param .t9
    addi $sp, $sp, -8
    lw $t0, -24($fp)
    sw $t0, 0($sp)
    # call imprimir, 2
    lw $a0, 8($sp)
    li $v0, 4                  # print_string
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
    addi $sp, $sp, 16           # saca los argumentos
    # .t10 = limite.1
    lw $t0, -8($fp)
    sw $t0, -32($fp)
    # param "local"
    addi $sp, $sp, -8
    la $t0, str3
    sw $t0, 0($sp)
    # param .t10
    addi $sp, $sp, -8
    lw $t0, -32($fp)
    sw $t0, 0($sp)
    # call imprimir, 2
    lw $a0, 8($sp)
    li $v0, 4                  # print_string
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
    addi $sp, $sp, 16           # saca los argumentos
    # .t11 = saludo
    la $t9, g_var_2
    lw $t0, 0($t9)
    sw $t0, -40($fp)
    # param .t11
    addi $sp, $sp, -8
    lw $t0, -40($fp)
    sw $t0, 0($sp)
    # param "mundo"
    addi $sp, $sp, -8
    la $t0, str4
    sw $t0, 0($sp)
    # call imprimir, 2
    lw $a0, 8($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 16           # saca los argumentos
    # .t12 = -7
    li $t0, 7
    neg $t0, $t0
    sw $t0, -48($fp)
    # .t13 = .t12 / 2
    lw $t0, -48($fp)
    li $t1, 2
    beq $t1, $zero, __err_div
    div $t0, $t1
    mflo $t0
    sw $t0, -56($fp)
    # .t14 = -2
    li $t0, 2
    neg $t0, $t0
    sw $t0, -64($fp)
    # .t15 = 7 / .t14
    li $t0, 7
    lw $t1, -64($fp)
    beq $t1, $zero, __err_div
    div $t0, $t1
    mflo $t0
    sw $t0, -72($fp)
    # .t16 = -5
    li $t0, 5
    neg $t0, $t0
    sw $t0, -80($fp)
    # param .t16
    addi $sp, $sp, -8
    lw $t0, -80($fp)
    sw $t0, 0($sp)
    # .t17 = call signo, 1
    jal f_signo
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -88($fp)
    # param 0
    addi $sp, $sp, -8
    li $t0, 0
    sw $t0, 0($sp)
    # .t18 = call signo, 1
    jal f_signo
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -96($fp)
    # param 9
    addi $sp, $sp, -8
    li $t0, 9
    sw $t0, 0($sp)
    # .t19 = call signo, 1
    jal f_signo
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -104($fp)
    # param .t13
    addi $sp, $sp, -8
    lw $t0, -56($fp)
    sw $t0, 0($sp)
    # param .t15
    addi $sp, $sp, -8
    lw $t0, -72($fp)
    sw $t0, 0($sp)
    # param .t17
    addi $sp, $sp, -8
    lw $t0, -88($fp)
    sw $t0, 0($sp)
    # param .t18
    addi $sp, $sp, -8
    lw $t0, -96($fp)
    sw $t0, 0($sp)
    # param .t19
    addi $sp, $sp, -8
    lw $t0, -104($fp)
    sw $t0, 0($sp)
    # call imprimir, 5
    lw $a0, 32($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 24($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 16($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 8($sp)
    li $v0, 1                  # print_int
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
    addi $sp, $sp, 40           # saca los argumentos
    # param 5
    addi $sp, $sp, -8
    li $t0, 5
    sw $t0, 0($sp)
    # .t20 = call mitad, 1
    jal f_mitad
    addi $sp, $sp, 8           # saca los argumentos
    s.d $f0, -112($fp)
    # .t21 = 2 * 3
    li $t0, 2
    li $t1, 3
    mul $t0, $t0, $t1
    sw $t0, -120($fp)
    # .t22 = .t21 + 4
    lw $t0, -120($fp)
    li $t1, 4
    add $t0, $t0, $t1
    sw $t0, -128($fp)
    # .t23 = (float) 2
    li $t0, 2
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -136($fp)
    # .t24 = 1.5 + .t23
    la $t9, dbl2
    l.d $f0, 0($t9)
    l.d $f2, -136($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -144($fp)
    # param .t20
    addi $sp, $sp, -8
    l.d $f0, -112($fp)
    s.d $f0, 0($sp)
    # param .t22
    addi $sp, $sp, -8
    lw $t0, -128($fp)
    sw $t0, 0($sp)
    # param .t24
    addi $sp, $sp, -8
    l.d $f0, -144($fp)
    s.d $f0, 0($sp)
    # call imprimir, 3
    l.d $f12, 16($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 8($sp)
    li $v0, 1                  # print_int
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
    addi $sp, $sp, 24           # saca los argumentos
    # acum = 0.0
    la $t9, dbl3
    l.d $f0, 0($t9)
    s.d $f0, -152($fp)
    # n = 0
    li $t0, 0
    sw $t0, -160($fp)
    # vacio = ""
    la $t0, str5
    sw $t0, -168($fp)
    # .t25 = acum
    l.d $f0, -152($fp)
    s.d $f0, -176($fp)
    # .t26 = n
    lw $t0, -160($fp)
    sw $t0, -184($fp)
    # .t27 = vacio
    lw $t0, -168($fp)
    sw $t0, -192($fp)
    # param "defecto:"
    addi $sp, $sp, -8
    la $t0, str6
    sw $t0, 0($sp)
    # param .t25
    addi $sp, $sp, -8
    l.d $f0, -176($fp)
    s.d $f0, 0($sp)
    # param .t26
    addi $sp, $sp, -8
    lw $t0, -184($fp)
    sw $t0, 0($sp)
    # param .t27
    addi $sp, $sp, -8
    lw $t0, -192($fp)
    sw $t0, 0($sp)
    # call imprimir, 4
    lw $a0, 24($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 16($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 8($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 0($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 32           # saca los argumentos
    # i = 0
    li $t0, 0
    sw $t0, -200($fp)
    # L3:
L3:
    # .t28 = i
    lw $t0, -200($fp)
    sw $t0, -208($fp)
    # .t29 = .t28 < 3
    lw $t0, -208($fp)
    li $t1, 3
    slt $t0, $t0, $t1
    sw $t0, -216($fp)
    # if_false .t29 goto L4
    lw $t0, -216($fp)
    beq $t0, $zero, L4
    # .t30 = acum
    l.d $f0, -152($fp)
    s.d $f0, -224($fp)
    # .t31 = i
    lw $t0, -200($fp)
    sw $t0, -232($fp)
    # .t32 = (float) .t31
    lw $t0, -232($fp)
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -240($fp)
    # .t33 = .t32 / 2.0
    l.d $f0, -240($fp)
    la $t9, dbl4
    l.d $f2, 0($t9)
    la $t9, dbl3
    l.d $f4, 0($t9)
    c.eq.d $f2, $f4
    bc1t __err_div
    div.d $f0, $f0, $f2
    s.d $f0, -248($fp)
    # .t34 = .t30 + .t33
    l.d $f0, -224($fp)
    l.d $f2, -248($fp)
    add.d $f0, $f0, $f2
    s.d $f0, -256($fp)
    # acum = .t34
    l.d $f0, -256($fp)
    s.d $f0, -152($fp)
    # .t35 = i
    lw $t0, -200($fp)
    sw $t0, -264($fp)
    # .t36 = .t35 + 1
    lw $t0, -264($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -272($fp)
    # i = .t36
    lw $t0, -272($fp)
    sw $t0, -200($fp)
    # goto L3
    j L3
    # L4:
L4:
    # .t37 = acum
    l.d $f0, -152($fp)
    s.d $f0, -280($fp)
    # .t38 = acum
    l.d $f0, -152($fp)
    s.d $f0, -288($fp)
    # .t39 = (float) 1
    li $t0, 1
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -296($fp)
    # .t40 = .t38 > .t39
    l.d $f0, -288($fp)
    l.d $f2, -296($fp)
    li $t0, 1
    c.lt.d $f2, $f0
    bc1t __cmp1
    li $t0, 0
__cmp1:
    sw $t0, -304($fp)
    # .t41 = acum
    l.d $f0, -152($fp)
    s.d $f0, -312($fp)
    # .t42 = .t41 != 1.5
    l.d $f0, -312($fp)
    la $t9, dbl2
    l.d $f2, 0($t9)
    li $t0, 1
    c.eq.d $f0, $f2
    bc1f __cmp2
    li $t0, 0
__cmp2:
    sw $t0, -320($fp)
    # .t43 = (float) 3
    li $t0, 3
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -328($fp)
    # .t44 = .t43 > 2.5
    l.d $f0, -328($fp)
    la $t9, dbl5
    l.d $f2, 0($t9)
    li $t0, 1
    c.lt.d $f2, $f0
    bc1t __cmp3
    li $t0, 0
__cmp3:
    sw $t0, -336($fp)
    # param "acum"
    addi $sp, $sp, -8
    la $t0, str7
    sw $t0, 0($sp)
    # param .t37
    addi $sp, $sp, -8
    l.d $f0, -280($fp)
    s.d $f0, 0($sp)
    # param .t40
    addi $sp, $sp, -8
    lw $t0, -304($fp)
    sw $t0, 0($sp)
    # param .t42
    addi $sp, $sp, -8
    lw $t0, -320($fp)
    sw $t0, 0($sp)
    # param .t44
    addi $sp, $sp, -8
    lw $t0, -336($fp)
    sw $t0, 0($sp)
    # call imprimir, 5
    lw $a0, 32($sp)
    li $v0, 4                  # print_string
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    l.d $f12, 24($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 16($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 32
    li $v0, 11                 # espacio
    syscall
    lw $a0, 8($sp)
    li $v0, 1                  # print_int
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
    addi $sp, $sp, 40           # saca los argumentos
    # j = 0
    li $t0, 0
    sw $t0, -344($fp)
    # L5:
L5:
    # .t45 = j
    lw $t0, -344($fp)
    sw $t0, -352($fp)
    # .t46 = .t45 < 2
    lw $t0, -352($fp)
    li $t1, 2
    slt $t0, $t0, $t1
    sw $t0, -360($fp)
    # if_false .t46 goto L6
    lw $t0, -360($fp)
    beq $t0, $zero, L6
    # .t47 = j
    lw $t0, -344($fp)
    sw $t0, -368($fp)
    # .t48 = .t47 + 1
    lw $t0, -368($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -376($fp)
    # j = .t48
    lw $t0, -376($fp)
    sw $t0, -344($fp)
    # goto L5
    j L5
    # L6:
L6:
    # .t49 = j
    lw $t0, -344($fp)
    sw $t0, -384($fp)
    # .t50 = .t49 == 2
    lw $t0, -384($fp)
    li $t1, 2
    seq $t0, $t0, $t1
    sw $t0, -392($fp)
    # .t51 = 3 - 5
    li $t0, 3
    li $t1, 5
    sub $t0, $t0, $t1
    sw $t0, -400($fp)
    # .t52 = -.t51
    lw $t0, -400($fp)
    neg $t0, $t0
    sw $t0, -408($fp)
    # param .t50
    addi $sp, $sp, -8
    lw $t0, -392($fp)
    sw $t0, 0($sp)
    # param .t52
    addi $sp, $sp, -8
    lw $t0, -408($fp)
    sw $t0, 0($sp)
    # call imprimir, 2
    lw $a0, 8($sp)
    li $v0, 1                  # print_int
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
    addi $sp, $sp, 16           # saca los argumentos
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
