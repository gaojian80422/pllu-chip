# 工具链前缀: 可通过 make CROSS=riscv32-unknown-elf- 覆盖
CROSS  ?= riscv64-linux-gnu-
CC      = $(CROSS)gcc
AS      = $(CROSS)as
LD      = $(CROSS)ld
OBJCOPY = $(CROSS)objcopy
OBJDUMP = $(CROSS)objdump

CFLAGS  = -march=rv32imc -mabi=ilp32 -Os -ffreestanding -nostdlib -Wall -I include/
ASFLAGS = -march=rv32imc -mabi=ilp32
LDFLAGS = -T link.ld -nostdlib -melf32lriscv

all: build/firmware.hex build/firmware.dis

build/firmware.elf: start.o main.o
	mkdir -p build
	$(LD) $(LDFLAGS) -o $@ start.o main.o

build/firmware.hex: build/firmware.elf
	$(OBJCOPY) -O verilog $< $@

build/firmware.dis: build/firmware.elf
	$(OBJDUMP) -d -M no-aliases $< > $@

start.o: start.S
	$(CC) $(ASFLAGS) -c -o $@ $<

main.o: src/main.c include/mmio.h
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -rf build *.o

.PHONY: all clean
