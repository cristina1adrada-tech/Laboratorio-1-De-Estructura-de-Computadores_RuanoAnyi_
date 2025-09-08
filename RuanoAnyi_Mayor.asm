# Archivo: RuanoAnyi_Mayor.asm
# Leer entre 3 y 5 numeros en una sola linea (separados por espacio o coma)
# Acepta numeros positivos y negativos
# Muestra el mayor de ellos

.data
    mensajeIngresar: .asciiz "Ingrese entre 3 y 5 numeros separados por espacio o coma: "
    mensajeError:    .asciiz "Debe ingresar entre 3 y 5 numeros.\n"
    mensajeMayor:    .asciiz "El numero mayor es: "
    saltoLinea:      .asciiz "\n"
    buffer: .space 100        # espacio para leer la linea

.text
.globl main

main:
    # Mostrar mensaje
    li $v0, 4
    la $a0, mensajeIngresar
    syscall

    # Leer cadena (syscall 8)
    li $v0, 8
    la $a0, buffer     # direccion donde guardar
    li $a1, 100        # tamaño maximo
    syscall

    # Inicializar variables
    la $t0, buffer     # $t0 = puntero a la cadena
    li $s0, 0          # contador de numeros
    li $s1, 0          # numero actual en construccion
    li $s2, 0          # flag: construyendo numero
    li $s3, -2147483648  # mayor encontrado
    li $s4, 0          # flag: negativo (1 = negativo, 0 = positivo)

parse_loop:
    lb $t1, 0($t0)      # cargar byte de la cadena
    beqz $t1, fin_parse # fin de la cadena (byte nulo)

    # Si es '-'
    li $t5, 45          # ASCII '-'
    beq $t1, $t5, mark_negative

    # Si es digito (48='0' a 57='9')
    li $t2, 48
    li $t3, 57
    blt $t1, $t2, not_digit
    bgt $t1, $t3, not_digit

    # Es un digito ? num = num*10 + (char-'0')
    mul $s1, $s1, 10
    sub $t4, $t1, $t2
    add $s1, $s1, $t4
    li $s2, 1           # flag: construyendo numero
    j next_char

mark_negative:
    li $s4, 1           # marcar signo negativo
    li $s2, 1           # flag: construyendo numero
    j next_char

not_digit:
    # Separador (espacio, coma, etc.)
    beq $s2, $zero, next_char   # si no estabamos construyendo, ignorar

    # Aplicar signo si negativo
    beq $s4, $zero, skip_neg
    sub $s1, $zero, $s1         # num = -num
skip_neg:

    # Guardar numero completo
    addi $s0, $s0, 1            # contador++
    ble $s1, $s3, no_update
    move $s3, $s1               # actualizar mayor
no_update:
    li $s1, 0                   # reset numero
    li $s2, 0                   # reset flag
    li $s4, 0                   # reset signo

next_char:
    addi $t0, $t0, 1
    j parse_loop

fin_parse:
    # Si termino cadena pero habia numero pendiente
    beq $s2, $zero, check_count

    beq $s4, $zero, skip_neg2
    sub $s1, $zero, $s1
skip_neg2:

    addi $s0, $s0, 1
    ble $s1, $s3, no_update2
    move $s3, $s1
no_update2:

check_count:
    # Validar cantidad [3,5]
    blt $s0, 3, errorCantidad
    bgt $s0, 5, errorCantidad

    # Mostrar resultado
    li $v0, 4
    la $a0, mensajeMayor
    syscall

    li $v0, 1
    move $a0, $s3
    syscall

    li $v0, 4
    la $a0, saltoLinea
    syscall

    j fin

errorCantidad:
    li $v0, 4
    la $a0, mensajeError
    syscall
    j main

fin:
    li $v0, 10
    syscall


