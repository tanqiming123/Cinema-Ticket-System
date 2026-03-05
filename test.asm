section .data
mainMenu db 10, "==== CINEMA BOOKING SYSTEM ====", 10
     db "1. Book Ticket", 10
     db "2. Cancel Ticket", 10
     db "3. Exit", 10
     db "Choose an option: "
mainMenuLen equ $ - mainMenu

movieMenu db 10, "Select Movie:", 10
          db "1. Avengers", 10
          db "2. Batman", 10
          db "Choose a movie: "
movieMenuLen equ $ - movieMenu

timeslot db 10, "1. 10:00pm - 00:00am", 10
         db "2. 11:00pm - 01:00am", 10
         db "3. 11:30pm - 01:30am", 10
         db "Please select a time:"
timeslotLen equ $ - timeslot

enterTicketNumber db 10, "How many ticket you want to buy (Maximum 9 ticket): "
enterTicketNumberLen equ $ - enterTicketNumber

seatLayout  db 10, "==========Seat Layout=========", 10
	    db "[01][02] [03][04][05] [06][07]", 10
	    db "[08][09] [10][11][12] [13][14]", 10
	    db "[15][16] [17][18][19] [20][21]", 10
	    db "[22][23] [24][25][26] [27][28]"
seatLayoutLen equ $ - seatLayout

chooseSeat db 10, "Choose the seat you want: "
chooseSeatLen equ $ - chooseSeat

receipt db 10, "Please press enter to confirm", 10
	db "Total Price: "
receiptLen equ $ - receipt

bookedSuccessful db 10, "Payment Successful."
bookedSuccessfulLen equ $ - bookedSuccessful

movieMsg db "Movie: "
movieMsgLen equ $ - movieMsg

timeMsg db 10, "Time: "
timeMsgLen equ $ - timeMsg

seatMsg db 10, "Seats: "
seatMsgLen equ $ - seatMsg

avengersName db "Avengers"
avengersNameLen equ $ - avengersName

batmanName db "Batman"
batmanNameLen equ $ - batmanName

time1 db "10:00pm - 00:00am"
time1Len equ $ - time1

time2 db "11:00pm - 01:00am"
time2Len equ $ - time2

time3 db "11:30pm - 01:30am"
time3Len equ $ - time3

nl db 10
space db " "

cancelPrompt db 10, "Cancel this ticket? (Y/N): "
cancelPromptLen equ $ - cancelPrompt

canceledMsg db 10, "Ticket has been canceled successfully.", 10
canceledMsgLen equ $ - canceledMsg

avengersPrice dd 15

batmanPrice dd 12

totalPrice dd 0

currentPrice dd 0

section .bss
choice resb 1
movieChoice resb 1
movieChoiceStored resb 1
time resb 1
ticketNumber resb 1
ticketNumberInt resd 1
seatInput resb 3
seatCount resb 1
seatIndex resb 1
selectedSeats resb 20
paid resb 2
numBuffer resb 4
cancelChoice resb 2

section .text
global _start

_start:
main_menu:
mov eax ,4
mov ebx ,1
mov ecx ,mainMenu
mov edx ,mainMenuLen
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, choice
mov edx, 2
int 0x80

cmp byte [choice], '1'
je book_ticket

cmp byte [choice], '2'
je cancel_ticket

cmp byte [choice], '3'
je exit_program

jmp main_menu

book_ticket:
mov eax, 4
mov ebx, 1
mov ecx, movieMenu
mov edx, movieMenuLen
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, movieChoice
mov edx, 2
int 0x80

cmp byte [movieChoice], '1'
je set_avengers_price

cmp byte [movieChoice], '2'
je set_batman_price

jmp book_ticket

set_avengers_price:
mov eax, [avengersPrice]
mov [currentPrice], eax
mov al, [movieChoice]
mov [movieChoiceStored], al
jmp choose_time

set_batman_price:
mov eax, [batmanPrice]
mov [currentPrice], eax
mov al, [movieChoice]
mov [movieChoiceStored], al
jmp choose_time

; -----Choose Time-----
choose_time:
mov eax, 4
mov ebx, 1
mov ecx, timeslot
mov edx, timeslotLen
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, time
mov edx, 2
int 0x80

cmp byte [time], '1'
je ticket_number

cmp byte [time], '2'
je ticket_number

cmp byte [time], '3'
je ticket_number

jmp choose_time

ticket_number:
mov eax, 4
mov ebx, 1
mov ecx, enterTicketNumber
mov edx, enterTicketNumberLen
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, ticketNumber
mov edx, 2
int 0x80

mov al, [ticketNumber]
cmp al, 0x0A
je ticket_number
sub al, '0'
cmp al, 1
jb ticket_number
cmp al, 9
ja ticket_number
movzx eax, al
mov [ticketNumberInt], al

mov eax, [ticketNumberInt]
imul eax, [currentPrice]
mov [totalPrice], eax

jmp seat_selection

seat_selection:
mov eax, 4
mov ebx, 1
mov ecx, seatLayout
mov edx, seatLayoutLen
int 0x80

mov al, [ticketNumberInt]
mov [seatCount], al
mov byte [seatIndex], 0
seat_loop:
cmp byte [seatCount], 0
je payment

ask_seat:
mov eax, 4
mov ebx, 1
mov ecx, chooseSeat
mov edx, chooseSeatLen
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, seatInput
mov edx, 3
int 0x80

mov al, [seatInput]
cmp al, '0'
jb ask_seat
cmp al, '9'
ja ask_seat
sub al, '0'

mov bl, 10
mul bl

mov bl, [seatInput + 1]
cmp bl, '0'
jb ask_seat
cmp bl, '9'
ja ask_seat
sub bl, '0'

add al, bl

cmp al, 1
jb ask_seat

cmp al, 28
ja ask_seat

mov al, [seatIndex]
movzx esi, al

mov al, [seatInput]
mov[selectedSeats + esi], al
inc esi
mov al, [seatInput + 1 ]
mov [selectedSeats + esi], al

add byte [seatIndex], 2

dec byte [seatCount]
jmp seat_loop

payment:
mov eax, 4
mov ebx, 1
mov ecx, receipt
mov edx, receiptLen
int 0x80

mov eax, [totalPrice]
call print_number

mov eax, 4
mov ebx, 1
mov ecx, nl
mov edx, 1
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, paid
mov edx, 2
int 0x80

mov eax, 4
mov ebx, 1
mov ecx, bookedSuccessful
mov edx, bookedSuccessfulLen
int 0x80

jmp main_menu

print_number:
mov ecx, numBuffer + 3
mov byte [ecx], 0
mov ebx, 10

.print_loop:
dec ecx
xor edx, edx
div ebx
add dl, '0'
mov [ecx], dl
test eax, eax
jnz .print_loop

mov eax, 4
mov ebx, 1
mov edx, numBuffer + 3
sub edx, ecx
int 0x80
ret

cancel_ticket:
mov al, [ticketNumberInt]
cmp al, 0
je main_menu

mov eax, 4
mov ebx, 1
mov ecx, movieMsg
mov edx, movieMsgLen
int 0x80

cmp byte [movieChoiceStored], '1'
je show_avengers
cmp byte [movieChoiceStored], '2'
je show_batman

jmp show_time

show_avengers:
mov eax, 4
mov ebx, 1
mov ecx, avengersName
mov edx, avengersNameLen
int 0x80
jmp show_time

show_batman:
mov eax, 4
mov ebx, 1
mov ecx, batmanName
mov edx, batmanNameLen
int 0x80

show_time:
mov eax, 4
mov ebx, 1
mov ecx, timeMsg
mov edx, timeMsgLen
int 0x80

cmp byte [time], '1'
je show_time1
cmp byte [time], '2'
je show_time2
cmp byte [time], '3'
je show_time3
jmp show_seats

show_time1:
mov eax, 4
mov ebx, 1
mov ecx, time1
mov edx, time1Len
int 0x80
jmp show_seats

show_time2:
mov eax, 4
mov ebx, 1
mov ecx, time2
mov edx, time2Len
int 0x80
jmp show_seats

show_time3:
mov eax, 4
mov ebx, 1
mov ecx, time3
mov edx, time3Len
int 0x80

show_seats:
mov eax, 4
mov ebx, 1
mov ecx, seatMsg
mov edx, seatMsgLen
int 0x80

mov al, [ticketNumberInt]
mov [seatCount], al
mov byte [seatIndex], 0

print_cancel_seats:
cmp byte [seatCount], 0
je cancel_done

mov al, [seatIndex]
movzx esi, al

mov eax, 4
mov ebx, 1
lea ecx, [selectedSeats + esi]
mov edx, 2
int 0x80

mov eax, 4
mov ebx, 1
mov ecx, space
mov edx, 1
int 0x80

add byte [seatIndex], 2
dec byte [seatCount]
jmp print_cancel_seats

cancel_done:
mov eax, 4
mov ebx, 1
mov ecx, cancelPrompt
mov edx, cancelPromptLen
int 0x80

mov eax, 3
mov ebx, 0
mov ecx, cancelChoice
mov edx, 2
int 0x80

cmp byte [cancelChoice], 'Y'
je do_cancel
cmp byte [cancelChoice], 'y'
je do_cancel
cmp byte [cancelChoice], 'N'
je main_menu
cmp byte [cancelChoice], 'n'
je main_menu

jmp cancel_done

do_cancel:
mov byte [ticketNumberInt], 0
mov byte [seatIndex], 0

mov eax, 4
mov ebx, 1
mov ecx, canceledMsg
mov edx, canceledMsgLen
int 0x80

jmp main_menu

exit_program:
mov eax, 1
xor ebx, ebx
int 0x80
