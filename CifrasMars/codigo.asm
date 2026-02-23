.data
    msg:    .space  1000    # espaço para a mensagem original
    cif:    .space  1000    # espaço para a mensagem cifrada
    input:  .asciiz "input.txt"
    output: .asciiz "output.txt"

.text
.globl  main
main:
    li $sp, 0x7ffffffc     # define o endereço inicial da pilha
    la $a0, input          # carrega o endereço do nome do arquivo de entrada
    li $a1, 0              # abre o arquivo de entrada para leitura
    li $v0, 13             # chama o serviço "open"
    syscall
    move $s0, $v0          # salva o descritor do arquivo de entrada em $s0
    la $a0, output         # carrega o endereço do nome do arquivo de saída
    li $a1, 1              # abre o arquivo de saída para escrita
    li $v0, 13             # chama o serviço "open"
    syscall
    move $t2, $v0          # salva o descritor do arquivo de saída em $t2
    jal read_file          # lê a mensagem do arquivo de entrada
    move $s2, $v0          # salva o tamanho da mensagem em $s2
    la $s0, msg            # carrega o endereço da mensagem original
    la $s1, cif            # carrega o endereço da mensagem cifrada
    jal loop               # cifra a mensagem
    move $s2, $v0          # salva o tamanho da mensagem cifrada em $s2
    la $a0, ($t2)          # carrega o descritor do arquivo de saída
    jal write_file         # escreve a mensagem cifrada no arquivo de saída
    li $v0, 16             # chama o serviço "close" para o arquivo de entrada
    move $a0, $s0
    syscall

    li $v0, 16            # chama o serviço "close" para o arquivo de saída
    move $a0, $s1
    syscall

    li $v0, 10            # sai do programa
    syscall

read_file:
    li $t0, 1024          # tamanho máximo do arquivo
    li $t1, 0             # contador de bytes lidos
    la $t2, msg           # endereço da mensagem

read_loop:
    li $v0, 14           # chama o serviço "read"
    move $a0, $s0        # carrega o descritor do arquivo
    add $a1, $t2, $t1    # carrega o endereço do buffer de leitura
    sub $a2, $t0, $t1    # calcula o tamanho restante do arquivo
    syscall
    add $t1, $t1, $v0    # incrementa o contador de bytes lidos
    bnez $v0, read_loop  # continua lendo até o final do arquivo
write_file:
    li $t0, 1024         # tamanho máximo do arquivo
    li $t1, 0            # contador de bytes escritos
write_loop:
    li $v0, 15           # chama o serviço "write"
    add $a1, $s0, $t1    # carrega o endereço do buffer de escrita
    sub $a2, $s2, $t1    # calcula o tamanho restante da mensagem
    syscall
    add $t1, $t1, $v0    # incrementa o contador de bytes escritos
    blt $t1, $s2, write_loop # continua escrevendo até o final da mensagem
    jr $ra
loop:
   lb $t0, ($s0)        # carrega um byte da mensagem original
   beqz $t0, end_loop   # se o byte for nulo, sai do loop
   addi $t0, $t0, 3     # adiciona 3 para cifrar com o método da Cifra de César
   sb $t0, ($s1)        # escreve o byte cifrado na mensagem cifrada
   addi $s0, $s0, 1     # incrementa o ponteiro da mensagem original
   addi $s1, $s1, 1     # incrementa o ponteiro da mensagem cifrada
   j loop
end_loop:
  addi $v0, $s1, -1000 # retorna o tamanho da mensagem cifrada em $v0
  jr $ra
