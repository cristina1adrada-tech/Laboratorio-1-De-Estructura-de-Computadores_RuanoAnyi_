# Autor: Ruano Anyi
# Programa: Encontrar el numero menor (automático sin pedir cantidad)
# Archivo: RuanoAnyi_Menor.asm

.data
msgNumeros:     .asciiz "Ingrese de 3 a 5 numeros separados por espacios o comas: "
msgResultado:   .asciiz "El numero menor es: "
msgError:       .asciiz "Error: Debe ingresar entre 3 y 5 numeros validos.\n"

buffer:         .space 256        # Buffer para entrada

.text
.globl main
main:

    # --- Pedir números directamente ---
    li $v0, 4
    la $a0, msgNumeros
    syscall

    li $v0, 8
    la $a0, buffer
    li $a1, 256
    syscall

    # Preparar parseo
    la $t1, buffer        # puntero al buffer
    li $t2, 0             # número temporal
    li $t3, 0             # contador de números válidos
    li $t4, 0x7FFFFFFF    # valor inicial "menor" = infinito

parse_loop:
    lb $t5, 0($t1)        # cargar caracter
    beqz $t5, fin_parse   # fin de cadena

    # Si es dígito
    blt $t5, 48, not_digit
    bgt $t5, 57, not_digit

    # acumulamos número: t2 = t2*10 + (caracter-48)
    mul $t2, $t2, 10
    addi $t6, $t5, -48
    add $t2, $t2, $t6
    j next_char

not_digit:
    # Fin de número si t2>0
    beq $t2, $zero, next_char
    addi $t3, $t3, 1              # contador++
    blt $t2, $t4, update_min
    j reset_num

update_min:
    move $t4, $t2                 # nuevo menor
reset_num:
    li $t2, 0

next_char:
    addi $t1, $t1, 1
    j parse_loop

fin_parse:
    # procesar último número si quedó pendiente
    beq $t2, $zero, check_count
    addi $t3, $t3, 1
    blt $t2, $t4, final_update
    j check_count

final_update:
    move $t4, $t2

check_count:
    # verificar que se ingresaron entre 3 y 5 números
    blt $t3, 3, errorCantidad
    bgt $t3, 5, errorCantidad

    # --- Mostrar resultado ---
    li $v0, 4
    la $a0, msgResultado
    syscall

    li $v0, 1
    move $a0, $t4
    syscall

    li $v0, 10
    syscall

errorCantidad:
    li $v0, 4
    la $a0, msgError
    syscall
    li $v0, 10
    syscall
