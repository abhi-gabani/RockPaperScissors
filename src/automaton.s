# vim:sw=2 syntax=asm
.text
  .globl simulate_automaton, print_tape

# Simulate one step of the cellular automaton
# Arguments:
#     $a0 : address of configuration in memory
#   0($a0): eca       (1 word)
#   4($a0): tape      (1 word)
#   8($a0): tape_len  (1 byte)
#   9($a0): rule      (1 byte)
#  10($a0): skip      (1 byte)
#  11($a0): column    (1 byte)
#
# Returns: Nothing, but updates the tape in memory location 4($a0)
simulate_automaton:
  lw $t0 4($a0) #tape
  lbu $t2 8($a0) #length
  lbu $t3 9($a0) #rule
  addiu $t4 $t2 -1
  
mkfulltape:
  andi $t5 $t0 1
  sllv $t5 $t5 $t2
  or $t0 $t0 $t5

  srlv $t1 $t0 $t4
  andi $t1 $t1 1
  sll $t0 $t0 1
  or $t0 $t0 $t1
#now tape is ready to be processed
  move $s1 $t2
  addiu $s1 $s1 1
  li $t9 0
lloop:
  addiu $s1 $s1 -1
  beqz $s1 reverse
  
  andi $t7 $t0 7 #last 3 bits
  srl $t0 $t0 1
  srlv $t8 $t3 $t7 #shifting rule accordingly
  andi $t8 $t8  1 #seperating bit
  sll $t9 $t9 1 
  beq $t8 1 haha1
  
  j lloop
haha1:
  ori $t9 $t9 1
  j lloop



reverse:
  li $t0 0
  move $s2 $t2
loopp: 
  
  sll $t0 $t0 1
  andi $t4 $t9 1
  or $t0 $t0 $t4
  srl $t9 $t9 1
  addiu $s2 $s2 -1
  bnez $s2 loopp
  
  sw $t0 4($a0)
  
  

  
  jr $ra



# Print the tape of the cellular automaton
# Arguments:
#     $a0 : address of configuration in memory
#   0($a0): eca       (1 word)
#   4($a0): tape      (1 word)
#   8($a0): tape_len  (1 byte)
#   9($a0): rule      (1 byte)
#  10($a0): skip      (1 byte)
#  11($a0): column    (1 byte)
#
# Return nothing, print the tape as follows:
#   Example:
#       tape: 42 (0b00101010)
#       tape_len: 8
#   Print:  
#       __X_X_X_
print_tape:
  lw $t0 4($a0)
  lb $t2 8($a0)
  move $s3 $t2
  addiu $s4 $t2 1
  li $t3 0
  li $t1 0
loop:
  sll $t3 $t3 1
  andi $t1 $t0 1
  srl $t0 $t0 1
  or $t3 $t3 $t1
  
  addiu $s3 $s3 -1
  blez $s3 realshit
  
  j loop
 
realshit:
  andi $t4 $t3 1
  srl $t3 $t3 1
  addiu $s4 $s4 -1
  blez $s4 done
  
  beqz $t4 print_
printx:
  li $a0 88
  li $v0 11
  syscall
  j realshit
print_:
  li $a0 95
  li $v0 11
  syscall
  j realshit

done:
 li $a0 10
 li $v0 11
 syscall
 jr $ra

