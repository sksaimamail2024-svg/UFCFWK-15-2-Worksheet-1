# Operating Systems – Worksheet 1: An Echo of Assembler

**Module:** UFCFWK-15-2 (Advanced Systems Programming)  
**Environment:** UWE `csctcloud.uwe.ac.uk`, VS Code Remote SSH

## Overview

This worksheet explores 32-bit x86 assembly with NASM, C interoperability, memory addressing, conditional jumps, loops and automated builds. Five separate assembly programs share the C driver and supplied assembly I/O library. The results below are based on recorded server executions.

## 1. Development environment and project structure

The server provides NASM 2.16.01, GCC 13.3.0 and GNU Make 4.3. The supplied `asm_io.asm` and `asm_io.inc` provide input/output routines and debugging macros. `driver.c` calls `asm_main()` using the C calling convention. The source files are in `src/`, while the Makefile is in the repository root.

![Assembly library verification](screenshots/00_assembly_environment.png)

## 2. Task 1 – Basic assembly programs

### 2.1 Predefined integer addition (lecture slide 18)

Source: `src/task1.asm`. The initialized integers are stored in `.data`, the result is reserved in `.bss`, and the instructions are in `.text`. The square brackets denote a memory operand rather than an immediate address.

```nasm
mov eax, [integer1]
add eax, [integer2]
mov [result], eax
call print_int
```

The program adds 15 and 6, stores 21 in memory and prints the result. The function saves and restores general-purpose registers using `pusha` and `popa`; `eax` is set to zero before returning to the C driver.

From the repository root:

```bash
make src/task1
./src/task1
```

![Integer addition](screenshots/01_task1_addition.png)

### 2.2 Interactive addition (lecture slide 22)

Source: `src/task1_2.asm`. The supplied `read_int` routine reads a number into EAX. Each input is saved before another input is read. `print_string` expects a string address in EAX, whereas `print_int` prints the integer value in EAX. Strings are null-terminated.

```bash
make src/task1_2
./src/task1_2
```

![Interactive addition](screenshots/02_task1_interactive.png)

| Input A | Input B | Expected | Observed |
| ---: | ---: | ---: | ---: |
| 25 | 35 | 60 | 60 |
| -10 | -20 | -30 | -30 |
| -15 | 25 | 10 | 10 |
| 0 | 0 | 0 | 0 |
| 100000 | 200000 | 300000 | 300000 |
| -50 | 50 | 0 | 0 |

![Addition tests](screenshots/03_task1_testing.png)

These tests use valid signed integers whose sums fit within 32 bits. The supplied `read_int` does not expose a conversion-success status to its caller, and overflow or malformed input is not handled by this example.

## 3. Task 2 – Loops and conditionals

### 3.1 Personalized welcome message

Source: `src/task2_welcome.asm`. The program reads a name and a repetition count, rejects counts outside 51–99, and prints a personalized message the requested number of times. The name buffer reserves 64 bytes. Bounded `scanf` input allows spaces in names and checks for conversion success.

The signed conditional jumps `jle` and `jge` enforce the exclusive boundaries. ECX holds the loop counter; `dec ecx` and `jnz` control repetition. The supplied print routines preserve the loop counter.

```bash
make src/task2_welcome
printf 'Alex\n51\n' | ./src/task2_welcome
```

| Count | Expected messages | Observed messages |
| ---: | ---: | ---: |
| -5 | 0 | 0 |
| 0 | 0 | 0 |
| 49 | 0 | 0 |
| 50 | 0 | 0 |
| 51 | 51 | 51 |
| 75 | 75 | 75 |
| 99 | 99 | 99 |
| 100 | 0 | 0 |
| 101 | 0 | 0 |

All rejected counts produced an error message. Full-name input (`Alex Smith`) was accepted, and the nonnumeric count `abc` was rejected.

![Welcome boundary tests](screenshots/04_task2_welcome_testing.png)

![Additional welcome tests](screenshots/05_task2_welcome_additional.png)

Limitation: integer conversion using `%d` does not strictly reject trailing characters after a valid number; overlong names and integer conversion overflow were not systematically tested.

### 3.2 Array initialization and summation

Source: `src/task2_sum.asm`. The final array size is 100 doublewords (`resd SIZE`), requiring 400 bytes. The initialization loop stores the values 1–100. A separate loop reads the stored elements and accumulates the total in EAX. ECX is a zero-based index; multiplying it by four selects the correct byte offset.

```nasm
add eax, [numbers + ecx * 4]
inc ecx
cmp ecx, SIZE
jl sum_loop
```

```bash
make src/task2_sum
./src/task2_sum
```

| Array size | Expected sum | Observed sum |
| ---: | ---: | ---: |
| 5 (practice) | 15 | 15 |
| 10 (intermediate) | 55 | 55 |
| 100 (final) | 5050 | 5050 |

The final result is consistent with the arithmetic series formula `100 * 101 / 2 = 5050`.

![Array logic and result](screenshots/06_task2_array_sum.png)

![Final size and successful build](screenshots/06a_array_size_100.png)

### 3.3 User-defined range summation

Source: `src/task2_range.asm`. The program initializes the same array and reads inclusive start and end values. It rejects a start below 1, an end above 100, reversed ranges and failed numeric conversions. These checks together establish `1 <= start <= end <= 100` before array access. Decrementing the starting value converts it into a zero-based index; the loop ends when ECX reaches the numeric end value, so the last selected element is included.

```bash
make src/task2_range
printf '10\n20\n' | ./src/task2_range
```

![Interactive range sum](screenshots/07_task2_range.png)

| Start | End | Expected | Observed |
| --- | --- | --- | --- |
| 1 | 100 | 5050 | 5050 |
| 10 | 20 | 165 | 165 |
| 1 | 10 | 55 | 55 |
| 50 | 50 | 50 | 50 |
| 100 | 100 | 100 | 100 |
| 90 | 100 | 1045 | 1045 |
| 0 | 10 | Error | Error |
| 1 | 101 | Error | Error |
| 20 | 10 | Error | Error |
| -5 | 10 | Error | Error |
| abc | 20 | Error | Error |
| 1 | 1 | 1 | 1 |

![Range testing](screenshots/08_task2_range_testing.png)

Limitation: as in the welcome program, `%d` does not provide strict whole-line validation, and numeric overflow is not systematically tested. Error messages are printed, but the common function epilogue returns zero even for invalid input.

## 4. Task 3 – Makefile

The root Makefile builds all five programs. It shares `driver.o` and `asm_io.o` between executables, while each program has its own object file and `asm_main` definition. A pattern rule builds assembly object files, and a static pattern rule links individual executables. `$<` represents the first prerequisite, `$@` the target, and `$^` the list of prerequisites. The include file is listed as a dependency of the program object files.

```bash
make clean
make
make src/task1
```

`-m32` selects 32-bit compilation and linking. `-fno-pie` and `-no-pie` support the addressing style of the lecture examples. `-Wl,-z,noexecstack` marks the executable stack segment non-executable, avoiding the warning caused by the older supplied library's missing GNU stack note.

![Clean target](screenshots/09_makefile_clean.png)

![Build all programs](screenshots/10_makefile_build.png)

### Incremental build tests

```bash
make
touch src/task2_sum.asm
make
make
./src/task2_sum
make src/task1
./src/task1
```

| Test | Observed result |
| --- | --- |
| Clean build | All five 32-bit ELF executables built |
| Unchanged build | Nothing to be done |
| Timestamp changed for `task2_sum.asm` | Only array object and executable rebuilt |
| Repeat build | Nothing to be done |
| Rebuilt array sum | 5050 |
| Individual target | Up to date; output 21 |

![Incremental build testing](screenshots/11_makefile_incremental.png)

## 5. Final verification

Run from the repository root:

```bash
make
./src/task1
printf '25\n35\n' | ./src/task1_2
printf 'Alex\n75\n' | ./src/task2_welcome | grep -oF 'Welcome, Alex!' | wc -l
printf 'Alex\n100\n' | ./src/task2_welcome
./src/task2_sum
printf '10\n20\n' | ./src/task2_range
printf '20\n10\n' | ./src/task2_range
```

All these recorded checks produced the expected results. The GNU stack segment was marked `RW`, not `RWE`, for each executable. This verifies the non-executable stack setting, not overall application security.

![Final execution and stack verification](screenshots/12_worksheet1_final_verification.png)

## 6. Troubleshooting and testing reflection

| Issue | Observed resolution |
| --- | --- |
| Missing `.note.GNU-stack` warning | Added the non-executable stack linker option and verified segment flags with `readelf`. |
| Welcome source file missing after interrupted command | Recreated the source file and ran boundary tests. |
| Array size initially 10 instead of 100 | Updated the size constant, rebuilt, and obtained 5050. |
| Initial range program summed the entire array | Added input, validation and range-based iteration, then tested inclusive bounds and invalid inputs. |

Intermediate evidence is preserved in `screenshots/practice/` and `screenshots/troubleshooting/`. The recorded tests support the stated results but do not establish exhaustive correctness.

## 7. Personal reflection

This worksheet introduced me to low-level programming using 32-bit x86 assembly and NASM. Compared with C programming in Worksheet 0, assembly required more attention to registers, memory addresses and the individual instructions executed by the processor.

The integer addition exercises helped me understand the difference between loading a memory address and accessing the value stored at that address. I also explored how assembly programs can communicate with C through the driver function and the supplied assembly I/O library.

The welcome message program demonstrated how conditional jumps and loops can replace high-level programming structures. Testing the boundary values of 50, 51, 99 and 100 was particularly useful for verifying the comparison logic.

During the array summation exercise, I initially used an array size of 10 instead of 100, which produced a result of 55. After correcting the array size, the program returned the required result of 5050. The range summation exercise further demonstrated the importance of zero-based indexing and validating inputs before accessing memory.

Another issue encountered was the linker warning regarding executable stack permissions. Adding the -Wl,-z,noexecstack option resolved the warning, and the updated permissions were verified using readelf.

The Makefile exercise demonstrated how automated compilation reduces repetitive work and improves dependency management. Incremental build testing confirmed that modifying one source file only required rebuilding the affected program.

Overall, this worksheet provided practical experience with assembly programming, memory manipulation, debugging, input validation and automated builds. These concepts form an important foundation for developing a small operating system in Worksheet 2.

Areas for Further Improvement

Develop greater independence in writing assembly instructions.

Improve understanding of stack management and calling conventions.

Implement stricter input validation and arithmetic overflow detection.

Gain more experience using register and memory debugging tools.

## 8. References and assistance

- Gaster, B. R. *Operating Systems: Worksheet 1 – An Echo of Assembler*. UWE Bristol, module teaching material.
- Gaster, B. R. *Introduction to Assembly Programming*. UWE Bristol, lecture slides, particularly slides 11–12, 18–22.
- Supplied `asm_io.asm` and `asm_io.inc` library files, associated with *PC Assembly Language*.

### AI Assistance Declaration

ChatGPT was used to support my learning of x86 assembly programming, including registers, memory addressing, conditional jumps, loops and interoperability between C and assembly. It provided explanations, implementation guidance, code examples and assistance with resolving compilation and linking errors.

AI was also used to suggest testing scenarios and explain Makefile dependency management. The programs were assembled, compiled and tested on the university's csctcloud environment, with actual execution results captured as evidence. Assistance was also received in structuring the README documentation. 

## 9. Collaboration

No collaboration with other students took place during
this worksheet. AI assistance is disclosed in Section 8.
