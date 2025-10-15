# vim:sw=2 syntax=asm
.data

.text
  .globl play_game_once

# Play the game once, that is
# (1) compute two moves (RPS) for the two computer players
# (2) Print (W)in (L)oss or (T)ie, whether the first player wins, looses or ties.
#
# Arguments:
#     $a0 : address of configuration in memory
#   0($a0): eca       (1 word)
#   4($a0): tape      (1 word)
#   8($a0): tape_len  (1 byte)
#   9($a0): rule      (1 byte)
#  10($a0): skip      (1 byte)
#  11($a0): column    (1 byte)
#
# Returns: Nothing, only print either character 'W', 'L', or 'T' to stdout
play_game_once:
  addiu $sp $sp -4
  sw $ra 0($sp)
  jal gen_byte
  move $s4 $v0
  
  
  jal gen_byte
  move $s5 $v0
  
  lw $ra 0($sp)
  addiu $sp $sp 4
  
  beq $s4 $s5 printt
  beqz $s4 itsrock
  beq $s4 1 itspaper
  beq $s4 2 itsscissor
  
itsrock:
  beq $s5 1 printl
  beq $s5 2 printw
  
itspaper:
  
  beq $s5 2 printl
  beq $s5 0 printw
  
itsscissor:
  beq $s5 0 printl
  beq $s5 1 printw

printt:
  li $a0 84
  li $v0 11
  syscall
  jr $ra
  
 printw:
  li $a0 87
  li $v0 11
  syscall
  jr $ra
  
printl:
  li $a0 76
  li $v0 11
  syscall
  
  jr $ra
