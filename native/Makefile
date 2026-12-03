CC = nspire-gcc
all: monodocs.luax.tns
monodocs.o: monodocs.c
	$(CC) -Wall -Wextra -Os -marm -c $< -o $@
monodocs.elf: monodocs.o
	nspire-ld $< -o $@
monodocs.luax.tns: monodocs.elf
	genzehn --input $< --output monodocs.zehn --name monodocs --240x320-support true
	make-prg monodocs.zehn $@
clean:
	rm -f monodocs.o monodocs.elf monodocs.zehn monodocs.luax.tns
