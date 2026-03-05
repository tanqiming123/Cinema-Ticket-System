# x86 Assembly Cinema Booking System

A command-line interface (CLI) application developed in **x86 Assembly (NASM)** for the Linux environment. This project demonstrates low-level programming concepts, including direct system calls, memory manipulation, and register-based arithmetic.

## 🎞️ Features
* **Dynamic Menu System:** Interactive CLI for booking, canceling, and checking ticket status.
* **Movie Selection:** Support for multiple movies (Avengers, Batman) with different pricing logic.
* **Time Slot Management:** Allows users to choose between various late-night screening times.
* **Seat Reservation:** Includes a visual seat layout `[01]-[28]` and allows multiple seat bookings in one transaction.
* **Real-time Billing:** Calculates total price based on ticket quantity and movie-specific rates.
* **Cancellation Logic:** View currently booked details and release seats through a confirmation prompt.

## 🛠️ Technical Implementation
* **Language:** x86 Assembly (NASM)
* **System Calls:** Uses `int 0x80` for I/O operations (sys_read, sys_write).
* **Registers:** Heavy use of `EAX`, `EBX`, `ECX`, and `EDX` for data flow control.
* **Memory Management:** Utilizes `.data` for static strings and layouts, and `.bss` for dynamic user input storage.

## 🚀 How to Run

### Prerequisites
* A Linux environment (or WSL).
* NASM assembler installed.
* `ld` linker (standard in `build-essential`).

### Compilation & Execution
Use the following commands to assemble and link the project:

1. **Assemble the code:**
   ```bash
   nasm -f elf32 cinema.asm -o cinema.o
