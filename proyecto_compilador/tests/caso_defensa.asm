.data
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
__noret_factorial: .asciiz "[ERROR DE EJECUCION] La funcion 'factorial' termino sin retornar un valor"
str1: .asciiz "Suma:"
str2: .asciiz "Error"
str3: .asciiz "While:"
str4: .asciiz "Factorial:"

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
    # func main():
f_main:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    addi $sp, $sp, -144
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # suma = 0
    li $t0, 0
    sw $t0, -8($fp)
    # i = 1
    li $t0, 1
    sw $t0, -16($fp)
    # L2:
L2:
    # .t8 = i
    lw $t0, -16($fp)
    sw $t0, -24($fp)
    # .t9 = .t8 <= 3
    lw $t0, -24($fp)
    li $t1, 3
    sle $t0, $t0, $t1
    sw $t0, -32($fp)
    # if_false .t9 goto L3
    lw $t0, -32($fp)
    beq $t0, $zero, L3
    # .t10 = suma
    lw $t0, -8($fp)
    sw $t0, -40($fp)
    # .t11 = .t10 + i
    lw $t0, -40($fp)
    lw $t1, -16($fp)
    add $t0, $t0, $t1
    sw $t0, -48($fp)
    # suma = .t11
    lw $t0, -48($fp)
    sw $t0, -8($fp)
    # .t12 = i
    lw $t0, -16($fp)
    sw $t0, -56($fp)
    # .t13 = .t12 + 1
    lw $t0, -56($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -64($fp)
    # i = .t13
    lw $t0, -64($fp)
    sw $t0, -16($fp)
    # goto L2
    j L2
    # L3:
L3:
    # n = 0
    li $t0, 0
    sw $t0, -72($fp)
    # L4:
L4:
    # .t14 = n
    lw $t0, -72($fp)
    sw $t0, -80($fp)
    # .t15 = .t14 < 2
    lw $t0, -80($fp)
    li $t1, 2
    slt $t0, $t0, $t1
    sw $t0, -88($fp)
    # if_false .t15 goto L5
    lw $t0, -88($fp)
    beq $t0, $zero, L5
    # .t16 = n
    lw $t0, -72($fp)
    sw $t0, -96($fp)
    # .t17 = .t16 + 1
    lw $t0, -96($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -104($fp)
    # n = .t17
    lw $t0, -104($fp)
    sw $t0, -72($fp)
    # goto L4
    j L4
    # L5:
L5:
    # .t18 = suma
    lw $t0, -8($fp)
    sw $t0, -112($fp)
    # .t19 = .t18 == 6
    lw $t0, -112($fp)
    li $t1, 6
    seq $t0, $t0, $t1
    sw $t0, -120($fp)
    # if_false .t19 goto L6
    lw $t0, -120($fp)
    beq $t0, $zero, L6
    # .t20 = suma
    lw $t0, -8($fp)
    sw $t0, -128($fp)
    # param "Suma:"
    addi $sp, $sp, -8
    la $t0, str1
    sw $t0, 0($sp)
    # param .t20
    addi $sp, $sp, -8
    lw $t0, -128($fp)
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
    # goto L7
    j L7
    # L6:
L6:
    # param "Error"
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
    # L7:
L7:
    # .t21 = n
    lw $t0, -72($fp)
    sw $t0, -136($fp)
    # param "While:"
    addi $sp, $sp, -8
    la $t0, str3
    sw $t0, 0($sp)
    # param .t21
    addi $sp, $sp, -8
    lw $t0, -136($fp)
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
    # param 5
    addi $sp, $sp, -8
    li $t0, 5
    sw $t0, 0($sp)
    # .t22 = call factorial, 1
    jal f_factorial
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -144($fp)
    # param "Factorial:"
    addi $sp, $sp, -8
    la $t0, str4
    sw $t0, 0($sp)
    # param .t22
    addi $sp, $sp, -8
    lw $t0, -144($fp)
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
