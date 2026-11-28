CC = gcc
NASM = nasm

CFLAGS = -m32 -Wall -Wextra -fno-pie
ASFLAGS = -f elf -I src/
LDFLAGS = -m32 -no-pie -Wl,-z,noexecstack

PROGRAMS = src/task1 \
           src/task1_2 \
           src/task2_welcome \
           src/task2_sum \
           src/task2_range

all: $(PROGRAMS)

src/driver.o: src/driver.c
	$(CC) $(CFLAGS) -c $< -o $@

src/asm_io.o: src/asm_io.asm
	$(NASM) $(ASFLAGS) -d ELF_TYPE $< -o $@

src/%.o: src/%.asm src/asm_io.inc
	$(NASM) $(ASFLAGS) $< -o $@

$(PROGRAMS): %: %.o src/driver.o src/asm_io.o
	$(CC) $(LDFLAGS) $^ -o $@

clean:
	rm -f src/*.o $(PROGRAMS)

.PHONY: all clean
