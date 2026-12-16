# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview

This project is a Numeric Data Inspector written in x86-64 assembly using NASM syntax. It shows how integer variables of different sizes are stored in memory, loaded into CPU registers, and used in basic arithmetic operations.

The program `numeric_inspector.asm` declares variables from 1 to 8 bytes, loads them into 64-bit registers with zero extension, copies them into .bss memory, and calculates addition, subtraction, multiplication, unsigned division, and signed addition.

## B. Environment and Program Structure

Environment:

- IDE: SASM
- Assembler: NASM
- Architecture: x86-64 (64-bit)
- Syntax: Intel / NASM

Program sections:

- section .data: holds initialized variables. The `MULTIPLIER` constant is also declared here, but it takes no memory.
- section .bss: reserves uninitialized memory for copied values and calculation results.
- section .text: holds the executable instructions.
- Entry point (global main / main:): marks where the program starts running.

Registers and memory: Memory stores variables, while CPU registers (RAX, RCX, RDX, R8, R9, R10) are used to transfer data and run arithmetic instructions. Volatile registers are used so registers that are callee-saved on Windows x64 (RBX, RSI, RDI) stay unchanged.

## C. Data Representation and Analysis

Declared variables and constants:

| Name | Directive | Size | Initial Value | Notes |
| :---- | :---- | :---- | :---- | :---- |
| `byte_value` | db | 1 byte (8 bits) | 0x2A | 42 in decimal |
| `word_value` | dw | 2 bytes (16 bits) | 0x1234 | 4660 in decimal |
| `dword_value` | dd | 4 bytes (32 bits) | 0x12345678 | 305419896 in decimal |
| `qword_value` | dq | 8 bytes (64 bits) | 0x1122334455667788 | 64-bit hex value |
| `first_number` | dq | 8 bytes (64 bits) | 125 | First operand |
| `second_number` | dq | 8 bytes (64 bits) | 8 | Second operand |
| `signed_number` | dq | 8 bytes (64 bits) | -37 | Negative number |
| `MULTIPLIER` | equ | 0 bytes | 3 | Constant |

Directives db, dw, dd, and dq allocate 1, 2, 4, and 8 bytes in memory. A variable takes real memory at runtime, while an equ constant is replaced with its value by the assembler at assembly time. `MULTIPLIER` is declared as the assignment requires, but the calculations do not use it.

Binary and hexadecimal representation of selected values:

| Decimal | Binary (low 8 bits) | Hexadecimal |
| :---- | :---- | :---- |
| 42 | 00101010 | 0x2A |
| 125 | 01111101 | 0x7D |
| 8 | 00001000 | 0x08 |
| -37 | 11011011 | 0xFFFFFFFFFFFFFFDB (64-bit) |
| -29 | 11100011 | 0xFFFFFFFFFFFFFFE3 (64-bit) |

Signed integer example (low 8 bits): 37 = 00100101, inverted = 11011010, plus 1 = 11011011 = 0xDB. In 64 bits all the upper bits are 1, which gives 0xFFFFFFFFFFFFFFDB.

Little-endian order of `qword_value`: x86-64 stores the least significant byte at the lowest memory address. In memory, 0x1122334455667788 is stored in this byte order: 88 77 66 55 44 33 22 11

Answers to Section 3 questions:

1. Decimal is base-10 (0-9). Binary is base-2 (0-1) used by hardware. Hexadecimal is base-16 (0-9, A-F), where one digit represents 4 bits.
2. 42 in binary is 00101010, and in hexadecimal is 0x2A.
3. Byte = 8 bits, word = 16 bits, doubleword = 32 bits, quadword = 64 bits.
4. Unsigned integers store only zero and positive numbers. Signed integers use the highest bit for the sign to store both negative and positive numbers.
5. Negative numbers use two's complement: invert all bits of the positive number and add 1. For -37, the 64-bit hex value is 0xFFFFFFFFFFFFFFDB.
6. Little-endian lets the CPU read smaller parts of a number from its base address without changing the pointer. For `qword_value`, the bytes in memory are 88 77 66 55 44 33 22 11.
7. Registers are fast storage cells inside the CPU accessed by name. Memory (RAM) is outside the CPU, larger, slower, and accessed by address.
8. MOVZX copies a smaller value into a 64-bit register and fills the upper bits with zeros.
9. MOV copies values of the same size, while MOVZX expands a smaller source to a larger register with zeros. For 32-bit values, `mov ecx` clears the upper 32 bits of RCX automatically.
10. The instruction pointer (RIP) holds the address of the next instruction. General-purpose registers hold operands and intermediate results during execution.

## D. Implementation and Results

How the code works:

- Data transfer: movzx loads `byte_value` into RAX and `word_value` into R8. `mov ecx` loads `dword_value` and clears the upper bits of RCX. mov loads the 64-bit values into RDX, R9, and R10, then the loaded values are copied from these registers into .bss variables.
- Operands: in `mov [rel stored_byte], rax` the destination is a memory operand (brackets mean the value at that address) and the source is a register operand. One mov cannot have two memory operands, so every copy between variables goes through a register.
- Arithmetic: add, sub, and imul calculate 125 + 8, 125 - 8, and 125 * 8. Before `div rcx`, `xor rdx, rdx` clears RDX because div divides the 128-bit pair RDX:RAX, putting the quotient in RAX and remainder in RDX. Signed addition (-37 + 8) uses add because negative numbers are stored in two's complement.

Verification table:

| Variable | Operation | Expected (Dec) | Expected (Hex) | Actual Result | Status |
| :---- | :---- | :---- | :---- | :---- | :---- |
| `stored_byte` | Copy `byte_value` | 42 | 0x2A | 42 (0x2A) | Pass |
| `stored_word` | Copy `word_value` | 4660 | 0x1234 | 4660 (0x1234) | Pass |
| `stored_dword` | Copy `dword_value` | 305419896 | 0x12345678 | 305419896 (0x12345678) | Pass |
| `stored_qword` | Copy `qword_value` | 1234605616436508552 | 0x1122334455667788 | 0x1122334455667788 | Pass |
| `res_add` | 125 + 8 | 133 | 0x85 | 133 | Pass |
| `res_sub` | 125 - 8 | 117 | 0x75 | 117 | Pass |
| `res_mul` | 125 * 8 | 1000 | 0x3E8 | 1000 | Pass |
| `res_div_quot` | 125 / 8 (quotient) | 15 | 0x0F | 15 | Pass |
| `res_div_rem` | 125 % 8 (remainder) | 5 | 0x05 | 5 | Pass |
| `res_signed_add` | -37 + 8 | -29 | 0xFFFFFFFFFFFFFFE3 | -29 | Pass |

SASM screenshots:

1. Successful build and run:

   ![Successful build and run](docs/screenshots/01_build_success.png)

2. Registers after loading values (Part B, Task 1):

   ![Registers after loading values (Part B, Task 1)](docs/screenshots/02_registers_loaded.png)

3. Registers after unsigned division (RAX = 15, RDX = 5):

   ![Registers after unsigned division (RAX = 15, RDX = 5)](docs/screenshots/03_division_result.png)

4. Registers at program end (RAX = -29):

   ![Registers at program end (RAX = -29)](docs/screenshots/04_signed_result.png)

5. Memory watch: addition, subtraction, multiplication, and division results:

   ![Memory watch: addition, subtraction, multiplication, and division results](docs/screenshots/05_memory_results.png)

6. Memory watch: signed result, stored values, and little-endian bytes of `qword_value`:

   ![Memory watch: signed result, stored values, and little-endian bytes of qword_value](docs/screenshots/06_little_endian.png)

## E. How to Assemble and Run

1. Open SASM.
2. Go to Settings -> Build, select NASM as the assembler and x64 as the mode.
3. Open `src/numeric_inspector.asm`.
4. Build and run the program with the toolbar buttons. The log should report success. The output window stays empty because the program prints nothing.
5. Set a breakpoint on `xor eax, eax` and press F5 to start debugging.
6. Open the registers and memory windows from the Debug menu and compare the values with the verification table.

## F. Reflection

Writing this program in assembly showed how data moves between memory and CPU registers during simple operations. I learned how to match operand sizes, clear upper bits with movzx, and prepare RDX:RAX before unsigned division. Unlike high-level languages, assembly has no hidden steps. Every register load, arithmetic instruction, and memory write is explicit, which makes it easy to inspect exact byte order and negative numbers in the debugger.

The main challenges were in debugging. While editing, I accidentally lost the two instructions that load R8 and ECX and had to restore them. I also entered several variable names in one row of the SASM memory window and got {0}, because each row accepts only one expression. Since RAX is overwritten by every operation, I could check all results together only in memory.
