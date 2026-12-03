.data
.align 3
g_var_0: .space 8
.align 3
g_var_1: .space 8
.align 2
__depth: .word 0
__err_div_msg: .asciiz "[ERROR DE EJECUCION] Division entre cero"
__err_stack_msg: .asciiz "[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas"
__noret_f: .asciiz "[ERROR DE EJECUCION] La funcion 'f' termino sin retornar un valor"
__noret_f_ret: .asciiz "[ERROR DE EJECUCION] La funcion 'f_ret' termino sin retornar un valor"
.align 3
dbl1: .double 2.5

.text
.globl main
main:
    li $t0, -8
    and $sp, $sp, $t0          # alinea la pila a 8 bytes (para los double)
    move $fp, $sp
    # t1 = 10
    li $t0, 10
    la $t9, g_var_0
    sw $t0, 0($t9)
    # x = 1
    li $t0, 1
    la $t9, g_var_1
    sw $t0, 0($t9)
    # call main, 0
    jal f_main
    # halt
    li $v0, 10
    syscall
    # func f(n):
f_f:
    addi $sp, $sp, -16
    sw $ra, 8($sp)
    sw $fp, 0($sp)
    move $fp, $sp
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # return n
    lw $v0, 16($fp)
    j __ret_f
    # end_func
    la $a0, __noret_f
    j __error
__ret_f:
    lw $t0, __depth
    addi $t0, $t0, -1
    sw $t0, __depth
    move $sp, $fp
    lw $fp, 0($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 16
    jr $ra
    # func f_ret(n):
f_f_ret:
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
    lw $t0, 16($fp)
    sw $t0, -8($fp)
    # .t2 = .t1 + 1
    lw $t0, -8($fp)
    li $t1, 1
    add $t0, $t0, $t1
    sw $t0, -16($fp)
    # return .t2
    lw $v0, -16($fp)
    j __ret_f_ret
    # end_func
    la $a0, __noret_f_ret
    j __error
__ret_f_ret:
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
    addi $sp, $sp, -112
    lw $t0, __depth
    addi $t0, $t0, 1
    sw $t0, __depth
    li $t1, 1000
    bgt $t0, $t1, __err_stack
    # .t3 = 2 + 3
    li $t0, 2
    li $t1, 3
    add $t0, $t0, $t1
    sw $t0, -8($fp)
    # y = .t3
    lw $t0, -8($fp)
    sw $t0, -16($fp)
    # .t4 = t1
    la $t9, g_var_0
    lw $t0, 0($t9)
    sw $t0, -24($fp)
    # .t5 = y
    lw $t0, -16($fp)
    sw $t0, -32($fp)
    # param .t4
    addi $sp, $sp, -8
    lw $t0, -24($fp)
    sw $t0, 0($sp)
    # param .t5
    addi $sp, $sp, -8
    lw $t0, -32($fp)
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
    # .t6 = x
    la $t9, g_var_1
    lw $t0, 0($t9)
    sw $t0, -40($fp)
    # x = 2
    li $t0, 2
    la $t9, g_var_1
    sw $t0, 0($t9)
    # .t7 = x
    la $t9, g_var_1
    lw $t0, 0($t9)
    sw $t0, -48($fp)
    # param .t6
    addi $sp, $sp, -8
    lw $t0, -40($fp)
    sw $t0, 0($sp)
    # param .t7
    addi $sp, $sp, -8
    lw $t0, -48($fp)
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
    # .t8 = x
    la $t9, g_var_1
    lw $t0, 0($t9)
    sw $t0, -56($fp)
    # x = 3
    li $t0, 3
    la $t9, g_var_1
    sw $t0, 0($t9)
    # .t9 = .t8 + x
    lw $t0, -56($fp)
    la $t9, g_var_1
    lw $t1, 0($t9)
    add $t0, $t0, $t1
    sw $t0, -64($fp)
    # param .t9
    addi $sp, $sp, -8
    lw $t0, -64($fp)
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # a = 7
    li $t0, 7
    sw $t0, -72($fp)
    # .t10 = a
    lw $t0, -72($fp)
    sw $t0, -80($fp)
    # param .t10
    addi $sp, $sp, -8
    lw $t0, -80($fp)
    sw $t0, 0($sp)
    # call imprimir, 1
    lw $a0, 0($sp)
    li $v0, 1                  # print_int
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # a.1 = 2.5
    la $t9, dbl1
    l.d $f0, 0($t9)
    s.d $f0, -88($fp)
    # .t11 = a.1
    l.d $f0, -88($fp)
    s.d $f0, -96($fp)
    # param .t11
    addi $sp, $sp, -8
    l.d $f0, -96($fp)
    s.d $f0, 0($sp)
    # call imprimir, 1
    l.d $f12, 0($sp)
    li $v0, 3                  # print_double
    syscall
    li $a0, 10
    li $v0, 11                 # salto de linea
    syscall
    addi $sp, $sp, 8           # saca los argumentos
    # param 4
    addi $sp, $sp, -8
    li $t0, 4
    sw $t0, 0($sp)
    # .t12 = call f, 1
    jal f_f
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -104($fp)
    # param 4
    addi $sp, $sp, -8
    li $t0, 4
    sw $t0, 0($sp)
    # .t13 = call f_ret, 1
    jal f_f_ret
    addi $sp, $sp, 8           # saca los argumentos
    sw $v0, -112($fp)
    # param .t12
    addi $sp, $sp, -8
    lw $t0, -104($fp)
    sw $t0, 0($sp)
    # param .t13
    addi $sp, $sp, -8
    lw $t0, -112($fp)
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
