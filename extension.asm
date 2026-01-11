	.data
kb_buf_size:	.word  0
kb_buf:		.space 1000
.text
.globl main

main:

j main_start # jump to main start to prevent running the print function

print:
	# This part I found it in the help part of the MMIO
	sll $t0, $t0, 20
	sll $t1, $t1, 8

	li $t2, 7

	or $t3, $t0, $t1
	or $t3, $t3, $t2

	li $t4, 0xffff000c
    	sw $t3, 0($t4)
    	
    	sw $t5, 0($t4)
    	# It ends here
    	jr $ra
    	
main_start:
	
li $t0, 0 # in column 0
li $t1, 0 # in row 0
li $t5, 'S' # print 'S'
jal print # by calling the function print

# print 'c'
li $t0, 1
li $t1, 0
li $t5, 'c'
jal print

# print 'o'
li $t0, 2
li $t1, 0
li $t5, 'o'
jal print

# print 'r'
li $t0, 3
li $t1, 0
li $t5, 'r'
jal print

# print 'e'
li $t0, 4
li $t1, 0
li $t5, 'e'
jal print

# print ':'
li $t0, 5
li $t1, 0
li $t5, ':'
jal print

# print ' '
li $t0, 6
li $t1, 0
li $t5, ' '
jal print

# print '0'
li $t0, 7
li $t1, 0
li $t5, '0'
jal print

li $t6, 0 # initiate $t6 with zero
	draw_1: # draws top row
		move $t0, $t6 # move it to $t0
		
		li $t1, 1 # keep $t1 as 1
		li $t5, '#' # print '#'
		jal print # call function print
		
    		add $t6, $t6, 1 # increment $t6
    		ble $t6, 11, draw_1# increment $t6
    		
li $t6, 0 # initiate $t6 with zero
	draw_2: # draws bottom row
		move $t0, $t6 # move it to $t0
		
		li $t1, 8 # keep $t1 as 8
		li $t5, '#' # print '#'
		jal print # call function print
		
    		add $t6, $t6, 1 # increment $t6
    		ble $t6, 11, draw_2 # check if it is less than or equal than 11
    		
li $t6, 2 # initiate $t6 with two
	draw_3: # draws left column
		move $t1, $t6 # move it to $t1
		
		li $t0, 0 # keep $t0 as 0
		li $t5, '#' # print '#'
		jal print # call function print
		
    		add $t6, $t6, 1 # increment $t6
    		ble $t6, 8, draw_3 # check if less than or equal to 8
    		
li $t6, 2 # initiate $t6 with two
	draw_4: # draws right column
		move $t1, $t6 # move it to $t1
		
		li $t0, 11 # keep $t0 as 11
		li $t5, '#' # print '#'
		jal print # call function print
		
    		add $t6, $t6, 1 # increment $t6
    		ble $t6, 8, draw_4 # check if it is less than or equal than 8
    	
# print 'P' in the middle og the grid		
li $t0, 5
li $t1, 4
li $t5, 'P'
jal print

# print 'E' in the top left corner of the grid
li $t0, 1
li $t1, 2
li $t5, 'E'
jal print

li $s1, 2 # row of enemy
li $s2, 1 # column of enemy

li $t6, 4 # row of player
li $t7, 5 # column of player

li $t9, 0 # Initialize score to 0

print_R:

	random: # generates the first random number to be the column number
		li $a1, 9 # make the upper bound 9
		li $v0, 42
		syscall

	add $a0, $a0, 1 # add 1 to the random number to make it range 1 to 10 to be within the grid
	beq $t6, $a0, random # check if it has the same coordinates as the palyer
	beq $s1, $a0, random # check if it has the same coordinates as the enemy
	
	    	move $t0, $a0 # move the random number to $t0 to print the column of the reward later on
	    	move $t8, $t0 # move the random number to $t8 which stores the column of the reward
   
	random_2: # generates the first random number to be the row number
		li $a1, 5 # make the upper bound 5
		li $v0, 42
		syscall

	add $a0, $a0, 2 # add 2 to the random number to make it range 1 to 10 to be within the grid
	beq $t7, $a0, random_2 # check if it has the same coordinates as the palyer
	beq $s2, $a0, random_2 # check if it has the same coordinates as the enemy
	
		# print 'R'
		move $t1, $a0
		move $a2, $t1
    		li $t5, 'R'
    		jal print
		

loop:
    	# input character from the MMIO and check if the input is zero which means that nothing has been pressed yet so it jumps to loop again
    	li $t0, 0xffff0000
	li $t1, 0xffff0004
	lw $t3, 0($t0)
	beqz $t3, loop
	
    	# when it is not zero which means a character is presse it store the ascii of this character in $t4
	lw $t4, 0($t1)
	move $a3, $t4
	
	# move the old coordinates befor changing them to be able to erease it
	move $t0, $t7
	move $t1, $t6
	
	# jump to the function that matches the character 'WASD'
	beq $t4, 68, right # check if the it is the ascii of 'D'
	beq $t4, 100, right # check if the it is the ascii of 'd'
	beq $t4, 65, left # check if the it is the ascii of 'A'
	beq $t4, 97, left # check if the it is the ascii of 'a'
	beq $t4, 87, up # check if the it is the ascii of 'W'
	beq $t4, 119, up # check if the it is the ascii of 'w'
	beq $t4, 83, down # check if the it is the ascii of 'S'
	beq $t4, 115, down # check if the it is the ascii of 's'
	
	j loop # if it reached this point this means a character were pressed but it is not 'WASD'


right:
	beq $t7, 10, game_over # check if you are on the last position so you can;t go right any more if true then jump to game over
	add $t7, $t7, 1 # if you are still in the grid then increment the 
	j move # then jump to move
	
left:
	beq $t7, 1, game_over # check if you are on the last position so you can't go left any more if true then jump to game over
	sub $t7, $t7, 1 # if you are still in the grid then decrement the column
	j move # then jump to move
	
up:
	beq $t6, 2, game_over # check if you are on the last position so you can't go up any more if true then jump to game over
	sub $t6, $t6, 1 # if you are still in the grid then decrement the row
	j move # then jump to move
	
down:
	beq $t6, 7, game_over # check if you are on the last position so you can't go down any more if true then jump to game over
	add $t6, $t6, 1 # if you are still in the grid then increment the 
	j move # then jump to move
	
	
move:
	# clear the old player by printing space
    	li $t5, ' '
    	jal print
	
	# print 'P' in the updated position
	move $t0, $t7
	move $t1, $t6
    	li $t5, 'P'
    	jal print

enemy_move:
    # Clear previous position
    move $t0, $s2  # enemy column
    move $t1, $s1  # enemy row
    li   $t5, ' '
    
    bne $t0, $t8, next # check if column of enemy is not the column of reward
    bne $t1, $a2, next # check if row of enemy is not the row of reward
    li $t5, 'R' # if both are not equal then an 'R' is printed normally
    next:
    
    jal  print # else the enemy steps over it then an R is printed afterwards in the same position

    # check the enemy position relatively to the player
    bgt $s1, $t6, enemy_up # check if the row of the player is above the enemy
    blt $s1, $t6, enemy_down # check if the row of the player is below the enemy
    bgt $s2, $t7, enemy_left # check if the column of the player is on the right of the enemy
    blt $s2, $t7, enemy_right # check if the column of the player is on the left of the enemy

enemy_up:
    sub  $s1, $s1, 1 # decrement the row of the enemy wich moves him up
    j enemy_draw # jump to enemy_draw
    
enemy_down:
    add  $s1, $s1, 1 # increment the row of the enemy wich moves him down
    j enemy_draw # jump to enemy_draw
    
enemy_left:
    sub  $s2, $s2, 1 # decrement the column of the enemy wich moves him left
    j enemy_draw # jump to enemy_draw
    
enemy_right:
    add  $s2, $s2, 1 # increment the column of the enemy wich moves him right
    j enemy_draw # jump to enemy_draw

enemy_draw:
    # draw the enemy in the new position
    move $t0, $s2
    move $t1, $s1
    li   $t5, 'E'
    jal  print

beq $t7, $s2, check_enemy_col # check if the enemy is in the same column then jump to check the row
    j continue # if not jump to continue

check_enemy_col:
    beq $t6, $s1, die # check if they are in the same row
    j continue # if not jump to continue

    die:
    j game_over # if both are true then jump to game over
           	
continue:

    # Compare player position ($t7, $t6) to reward position ($t3, $t4)
    beq $t7, $t8, check_reward_col # check if they are in the same column
    j loop # if not jump to loop again

check_reward_col:
    beq $t6, $a2, collect_reward # check if they are in the same row
    j loop # if not jump to loop again

    collect_reward: # if both are true then collect the reward
    add $t9, $t9, 1 # Increment score by 1

    # Update score display
    jal update_score_display
	
    j print_R # jump to print_R to print a new R
    

update_score_display: # function that update the score

	beq $t9, 1, score_1 # check if $t9 equal 1 then jump to score one which prints 5
	beq $t9, 2, score_2 # check if score is 2 that print 10
	beq $t9, 3, score_3 # check if score is 3 that print 15
	beq $t9, 4, score_4 # check if score is 4 that print 20
	beq $t9, 5, score_5 # check if score is 5 that print 25
	beq $t9, 6, score_6 # check if score is 6 that print 30
	beq $t9, 7, score_7 # check if score is 7 that print 35
	beq $t9, 8, score_8 # check if score is 8 that print 40
	beq $t9, 9, score_9 # check if score is 9 that print 45
	beq $t9, 10, score_10 # check if score is 10 that print 50
	beq $t9, 11, score_11 # check if score is 11 that print 55
	beq $t9, 12, score_12 # check if score is 12 that print 60
	beq $t9, 13, score_13 # check if score is 13 that print 65
	beq $t9, 14, score_14 # check if score is 14 that print 70
	beq $t9, 15, score_15 # check if score is 15 that print 75
	beq $t9, 16, score_16 # check if score is 16 that print 80
	beq $t9, 17, score_17 # check if score is 17 that print 85
	beq $t9, 18, score_18 # check if score is 18 that print 90
	beq $t9, 19, score_19 # check if score is 19 that print 95
	beq $t9, 20, score_20 # check if score is 20 that print 100
    
score_1:
	# print 5
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_2:
	# print 10
    	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '1'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_3:
	# print 15
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '1'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_4:
	# print 20
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '2'
    	jal print
  
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_5:
	# print 25
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '2'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_6:
	# print 30
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '3'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_7:
	# print 35
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '3'
    	jal print
  
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_8:
	# print 40
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '4'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_9:
	# print 45
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '4'
    	jal print
   
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_10:
	# print 50
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '5'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return
    	
score_11:
	# print 55
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '5'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return
    	
score_12:
	# print 60
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '6'
    	jal print
  
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_13:
	# print 65
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '6'
    	jal print
   
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_14:
	# print 70
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '7'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_15:
	# print 75
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '7'
    	jal print

	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_16:
	# print 80
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '8'
    	jal print
    	    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_17:
	# print 85
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '8'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_18:
	# print 90
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '9'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return

score_19:
	# print 95
	move $s3, $ra # move the return address because it will be changed by the jal print
	li $t0, 7
	li $t1, 0
    	li $t5, '9'
    	jal print
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '5'
    	jal print
    	move $ra, $s3 # restore the value of the return address to go back to the line
    	j return
    	
score_20:
	# print 100 and jump to game over
	li $t0, 7
	li $t1, 0
    	li $t5, '1'
    	jal print
    	move $ra, $s3
    	
	li $t0, 8
	li $t1, 0
    	li $t5, '0'
    	jal print
    	
	li $t0, 9
	li $t1, 0
    	li $t5, '0'
    	jal print
    	j game_over
   
return:

    jr $ra # jump to the line where the function is called

game_over:

	# print ' ' deletw the player
	move $t0, $t7
	move $t1, $t6
    	li $t5, ' '
    	jal print
	
	li $t6, 0
	clear_1: # same as draw_1 but prints spaces instead of hashtags to clear the top row
		move $t0, $t6
		li $t1, 1
    		li $t5, ' '
    		jal print
    		
    		add $t6, $t6, 1
    		ble $t6, 11, clear_1
    		
    	li $t6, 1
	clear_2: # same as draw_3 but prints spaces instead of hashtags to clear the left column
		li $t0, 0
		move $t1, $t6
    		li $t5, ' '
    		jal print
    		
    		add $t6, $t6, 1
    		ble $t6, 8, clear_2


	li $t6, 0
	clear_3: # same as draw_2 but prints spaces instead of hashtags to clear the top row
		move $t0, $t6
		li $t1, 8
    		li $t5, ' '
    		jal print
    		
    		add $t6, $t6, 1
    		ble $t6, 11, clear_3
    		
    	li $t6, 1
	clear_4: # same as draw_4 but prints spaces instead of hashtags to clear the right column
		li $t0, 11
		move $t1, $t6
    		li $t5, ' '
    		jal print
    		
    		add $t6, $t6, 1
    		ble $t6, 8, clear_4
    		
    		
    	# print ' ' deletw the reward
	move $t0, $t8
	move $t1, $a2
    	li $t5, ' '
    	jal print
    	
    	# print ' ' deletw the enemy
    	move $t0, $s2
	move $t1, $s1
    	li $t5, ' '
    	jal print
		
	# print 'G'
	li $t0, 0
	li $t1, 1
    	li $t5, 'G'
    	jal print
    	
    	# print 'A'
    	li $t0, 1
	li $t1, 1
    	li $t5, 'A'
    	jal print
    	
    	# print 'M'
    	li $t0, 2
	li $t1, 1
    	li $t5, 'M'
    	jal print
    	
    	# print 'E'
    	li $t0, 3
	li $t1, 1
    	li $t5, 'E'
    	jal print
    	
    	# print ' '
    	li $t0, 4
	li $t1, 1
	li $t5, ' '
    	jal print
    	
    	# print 'O'
    	li $t0, 5
	li $t1, 1
	li $t5, 'O'
    	jal print
    	
    	# print 'V'
    	li $t0, 6
	li $t1, 1
	li $t5, 'V'
    	jal print
    	
    	# print 'E'
    	li $t0, 7
	li $t1, 1
	li $t5, 'E'
    	jal print
    	
    	# print 'R'
    	li $t0, 8
	li $t1, 1
	li $t5, 'R'
    	jal print
    	
# exit
li $v0, 10
syscall
