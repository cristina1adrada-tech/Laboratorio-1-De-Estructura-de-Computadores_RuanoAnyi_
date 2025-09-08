# Autor: Ruano Anyi
# Programa: Serie Fibonacci y suma
# Archivo: RuanoAnyi_Fibonacci.asm

.data
msgCantidad:    .asciiz "Ingrese la cantidad de numeros de la serie Fibonacci: "
msgSerie:       .asciiz "La serie es: "
msgSuma:        .asciiz "\nLa suma de la serie es: "
coma:           .asciiz ", "

.text
.globl main
main:

    # --- Pedir cantidad ---
    li $v0, 4
    la $a0, msgCantidad
    syscall

    li $v0, 5
    syscall
    move $t0, $v0        # $t0 = cantidad de numeros a generar

    # Inicializar variables
    li $t1, 0            # primer numero Fibonacci
    li $t2, 1            # segundo numero Fibonacci
    li $t3, 0            # contador
    li $t4, 0            # suma acumulada

    # Mostrar encabezado
    li $v0, 4
    la $a0, msgSerie
    syscall

fibo_loop:
    bge $t3, $t0, fin_fibo   # si contador >= cantidad, salir

    # Imprimir el número actual ($t1)
    li $v0, 1
    move $a0, $t1
    syscall

    # Imprimir coma si no es el último número
    addi $t3, $t3, 1
    beq $t3, $t0, no_coma

    li $v0, 4
    la $a0, coma
    syscall

no_coma:
    # Acumular en suma
    add $t4, $t4, $t1

    # Calcular siguiente Fibonacci
    add $t5, $t1, $t2   # t5 = t1 + t2
    move $t1, $t2       # t1 = t2
    move $t2, $t5       # t2 = t5

    j fibo_loop

fin_fibo:
    # Mostrar suma
    li $v0, 4
    la $a0, msgSuma
    syscall

    li $v0, 1
    move $a0, $t4
    syscall

    # Salir
    li $v0, 10
    syscall
