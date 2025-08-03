.intel_syntax noprefix

.globl _start

exit:
mov rax, 60
mov rdi, 0
syscall

fail:
mov rax, 60
mov rdi, 1
syscall

ascii_to_num:
cmp rdi, '0'
jb fail
cmp rdi, '9'
ja fail
mov rax, rdi
sub rax, '0'
ret

strlen:
mov rax, 0
loop_strlen:
cmp BYTE PTR[rdi], 0
je done_strlen
inc rax
inc rdi
jmp loop_strlen
done_strlen:
ret

_start:
cmp QWORD PTR[rsp], 1
jbe exit

mov r8, QWORD PTR[rsp + 16] # r8 = argv[1];
mov rdi, r8
call strlen
mov r9, 0 # accumulator

mov r10, rax # int max = strlen(argv[1])
mov r11, 0 # int i = 0
loop_process_input:
imul r9, 10
mov rdi, 0
mov dil, BYTE PTR[r8 + r11]
call ascii_to_num
add r9, rax

inc r11
cmp r11, r10
jb loop_process_input

mov rax, r9
cmp rax, 1
ja loop_calculate_factorial
mov rax, 1 # 0! = 1 && 1! = 1
jmp done_calculate_factorial
loop_calculate_factorial:
dec r9
mulq r9
cmp r9, 1
ja loop_calculate_factorial
done_calculate_factorial:

# convert the result into a string and push it onto the stack
mov r9, 10
dec rsp
mov BYTE PTR[rsp], 0x0A
loop_push_result:
cmp rax, 0
je done_push_result
mov rdx, 0
divq r9
add rdx, '0'
dec rsp
mov BYTE PTR[rsp], dl 
jmp loop_push_result
done_push_result:
mov rdi, rsp 
call strlen

mov rdi, 1
mov rsi, rsp
mov rdx, rax
mov rax, 1
syscall
jmp exit

