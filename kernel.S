.syntax unified @ Yedynyi syntaksys ARM/Thumb
.cpu cortex-m4 @ Tsilovyi protsesor Cortex-M4
.thumb @ Vykorystovuietsia Thumb-rezhym

.global vtable_kernel @ Robymo tablytsiu vektoriv kernel hlobalnoiu
.global __kernel_reset__ @ Robymo RESET-obrobnyk kernel hlobalnym

.type vtable_kernel, %object @ Typ symvolu yak obiekt
.type __kernel_reset__, %function @ Typ symvolu yak funktsiiu

.section .interrupt_vector @ Sektsiia tablytsi vektoriv kernel
vtable_kernel: @ Pochatok tablytsi vektoriv kernel
.word __stack_start @ Pochatkove znachennia stekovoho pokazhchyka kernel
.word __kernel_reset__ + 1 @ Adresa RESET-obrobnyka kernel z Thumb-bitom
.size vtable_kernel, .-vtable_kernel @ Rozmir tablytsi vektoriv kernel

.section .rodata @ Sektsiia konstantnykh riadkiv
kernel_msg: .asciz "kernel started" @ Povidomlennia pro start kernel
result_msg: .asciz "result in r0: " @ Pidpys pered rezultatom

.section .text @ Sektsiia vykonuvanoho kodu
__kernel_reset__: @ Tochka vkhodu kernel pislia RESET
ldr r0, =__stack_start @ Zavtazhuemo adresu vershyny steka kernel
mov sp, r0 @ Initsializuiemo stek kernel

ldr r0, =kernel_msg @ Zavtazhuemo adresu startovoho povidomlennia
bl dbgput_line @ Vyvodymo povidomlennia v konsol

mov r0, #7 @ r0 = a
mov r1, #6 @ r1 = b
mov r2, #5 @ r2 = c

mul r3, r0, r1 @ r3 = a * b
cmp r3, #10 @ Pereviriaiemo umovu a * b >= 10
blt product_less @ Perekhid, yakshcho doboutok menshyi 10

orr r4, r0, r1 @ r4 = a OR b
mul r0, r4, r2 @ r0 = (a OR b) * c
b print_result @ Perekhid do vyvedennia rezultatu

product_less: @ Hilka dlia vypadku a * b < 10
mul r0, r3, r2 @ r0 = a * b * c

print_result: @ Vyvedennia tekstu i rezultatu
push {r0} @ Tymchasovo zberihaiemo rezultat
ldr r0, =result_msg @ Zavtazhuemo adresu tekstovoho pidpysu
bl dbgput @ Vyvodymo pidpys bez perekhodu na novyi riadok
pop {r0} @ Povernutayemo rezultat u r0
bl dbgput_num @ Vyvodymo rezultat u shistnadtsiatkovomu formati

kernel_end: @ Kintseva mitka kernel
b kernel_end @ Pislia zavershennia roboty zalyshaiemosia u tsykli
.size __kernel_reset__, .-__kernel_reset__ @ Rozmir RESET-obrobnyka
