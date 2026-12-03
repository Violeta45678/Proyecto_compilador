.data
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
.align 3
dbl1: .double 2.0
.align 3
dbl2: .double 0.0
__noret_mitad: .asciiz "[ERROR DE EJECUCION] La funcion 'mitad' termino sin retornar un valor"
str1: .asciiz "Hola"
str2: .asciiz " mundo"
str3: .asciiz "Hola mundo"
str4: .asciiz "Otro"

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
    # func mitad(n):
f_mitad:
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
    # .t1 = n
    l.d $f0, 16($fp)
    s.d $f0, -8($fp)
    # .t2 = .t1 / 2.0
    l.d $f0, -8($fp)
    la $t9, dbl1
    l.d $f2, 0($t9)
    la $t9, dbl2
    l.d $f4, 0($t9)
    c.eq.d $f2, $f4
    bc1t __err_div
    div.d $f0, $f0, $f2
    s.d $f0, -16($fp)
    # return .t2
    l.d $f0, -16($fp)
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
    addi $sp, $sp, -168
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t3 = "Hola" + " mundo"
    la $a0, str1
    la $a1, str2
    jal __concat
    sw $v0, -8($fp)
    # texto = .t3
    lw $t0, -8($fp)
    sw $t0, -16($fp)
    # .t4 = (float) 5
    li $t0, 5
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -24($fp)
    # param .t4
    addi $sp, $sp, -8
    l.d $f0, -24($fp)
    s.d $f0, 0($sp)
    # .t5 = call mitad, 1
    jal f_mitad
    addi $sp, $sp, 8           # saca los argumentos
    s.d $f0, -32($fp)
    # x = .t5
    l.d $f0, -32($fp)
    s.d $f0, -40($fp)
    # .t6 = 2 * 3
    li $t0, 2
    li $t1, 3
    mul $t0, $t0, $t1
    sw $t0, -48($fp)
    # .t7 = .t6 + 4
    lw $t0, -48($fp)
    li $t1, 4
    add $t0, $t0, $t1
    sw $t0, -56($fp)
    # n = .t7
    lw $t0, -56($fp)
    sw $t0, -64($fp)
    # sin_usar = 0
    li $t0, 0
    sw $t0, -72($fp)
    # .t8 = texto
    lw $t0, -16($fp)
    sw $t0, -80($fp)
    # .t9 = texto
    lw $t0, -16($fp)
    sw $t0, -88($fp)
    # .t10 = .t9 == "Hola mundo"
    lw $a0, -88($fp)
    la $a1, str3
    jal __strequal
    sw $v0, -96($fp)
    # .t11 = texto
    lw $t0, -16($fp)
    sw $t0, -104($fp)
    # .t12 = .t11 != "Otro"
    lw $a0, -104($fp)
    la $a1, str4
    jal __strequal
    xori $v0, $v0, 1
    sw $v0, -112($fp)
    # param .t8
    addi $sp, $sp, -8
    lw $t0, -80($fp)
    sw $t0, 0($sp)
    # param .t10
    addi $sp, $sp, -8
    lw $t0, -96($fp)
    sw $t0, 0($sp)
    # param .t12
    addi $sp, $sp, -8
    lw $t0, -112($fp)
    sw $t0, 0($sp)
    # call imprimir, 3
    lw $a0, 16($sp)
    li $v0, 4                  # print_string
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
    addi $sp, $sp, 24           # saca los argumentos
    # .t13 = x
    l.d $f0, -40($fp)
    s.d $f0, -120($fp)
    # .t14 = n
    lw $t0, -64($fp)
    sw $t0, -128($fp)
    # .t15 = -7
    li $t0, 7
    neg $t0, $t0
    sw $t0, -136($fp)
    # .t16 = .t15 / 2
    lw $t0, -136($fp)
    li $t1, 2
    beq $t1, $zero, __err_div
    div $t0, $t1
    mflo $t0
    sw $t0, -144($fp)
    # .t17 = x
    l.d $f0, -40($fp)
    s.d $f0, -152($fp)
    # .t18 = (float) 2
    li $t0, 2
    mtc1 $t0, $f0
    cvt.d.w $f0, $f0
    s.d $f0, -160($fp)
    # .t19 = .t17 > .t18
    l.d $f0, -152($fp)
    l.d $f2, -160($fp)
    li $t0, 1
    c.lt.d $f2, $f0
    bc1t __cmp1
    li $t0, 0
__cmp1:
    sw $t0, -168($fp)
    # param .t13
    addi $sp, $sp, -8
    l.d $f0, -120($fp)
    s.d $f0, 0($sp)
    # param .t14
    addi $sp, $sp, -8
    lw $t0, -128($fp)
    sw $t0, 0($sp)
    # param .t16
    addi $sp, $sp, -8
    lw $t0, -144($fp)
    sw $t0, 0($sp)
    # param .t19
    addi $sp, $sp, -8
    lw $t0, -168($fp)
    sw $t0, 0($sp)
    # call imprimir, 4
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
    addi $sp, $sp, 32           # saca los argumentos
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
