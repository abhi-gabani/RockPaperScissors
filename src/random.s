# vim:sw=2 syntax=asm
.data

.text
  .globl gen_byte, gen_bit

# Arguments:
#     $a0 : address of configuration in memory
#   0($a0): eca       (1 word)
#   4($a0): tape      (1 word)
#   8($a0): tape_len  (1 byte)
#   9($a0): rule      (1 byte)
#  10($a0): skip      (1 byte)
#  11($a0): column    (1 byte)
#
# Return value:
#  Compute the next valid byte (00, 01, 10) and put into $v0
#  If 11 would be returned, produce two new bits until valid
#
gen_byte:
  addiu $sp $sp -4
  sw $ra 0($sp)
  
  jal gen_bit
  move $s7 $v0
  sll $s7 $s7 1
  
  jal gen_bit
 
  move $t2 $v0
  or $v0 $s7 $t2
  
  bge $v0 3 gen_byte
  
  lw $ra 0($sp)
  addiu $sp $sp 4
  
  jr $ra

# Arguments:
#     $a0 : address of configuration in memory
#   0($a0): eca       (1 word)
#   4($a0): tape      (1 word)
#   8($a0): tape_len  (1 byte)
#   9($a0): rule      (1 byte)
#  10($a0): skip      (1 byte)
#  11($a0): column    (1 byte)
#
# Return value:
#  Look at the field {eca} and use the associated random number generator to generate one bit.
#  Put the computed bit into $v0
  
gen_bit:
eca:
  lw $t0 0($a0)
  lb $s6 10($a0)
 
  
  beqz $t0 lol
  
skip :
  addiu $s6 $s6 -1
  addiu $sp $sp -4
  sw $ra 0($sp)
  jal simulate_automaton
  lw $ra 0($sp)
  addiu $sp $sp 4
  
  bnez $s6 skip
  
column:
  lb $t4 11($a0)
  lb $t6 8($a0)
  addiu $t6 $t6 -1
  subu  $t4 $t6 $t4 
  
  lw $t5 4($a0)
  srlv $t5 $t5 $t4
  andi $v0 $t5 1
  j endthis
  
lol:
  move $t1 $a0
  li $a0 0
  li $v0 41
  syscall
  andi $v0 $a0 1
  move $a0 $t1
endthis:
  jr $ra
