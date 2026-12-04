CC = nspire-gcc
all: monodocs.luax.tns MonoProgramTemplate.tns
monodocs.o: monodocs.c
	$(CC) -Wall -Wextra -Os -marm -c $< -o $@
monodocs.elf: monodocs.o
	nspire-ld $< -o $@
monodocs.luax.tns: monodocs.elf
	genzehn --input $< --output monodocs.zehn --name monodocs --240x320-support true
	make-prg monodocs.zehn $@
clean:
	rm -f monodocs.o monodocs.elf monodocs.zehn monodocs.luax.tns monoprogram.o monoprogram.elf monoprogram.zehn MonoProgramTemplate.tns

monoprogram.o: monoprogram.c
	$(CC) -Wall -Wextra -Os -marm -c $< -o $@
monoprogram.elf: monoprogram.o
	nspire-ld $< -o $@
MonoProgramTemplate.tns: monoprogram.elf
	genzehn --input $< --output monoprogram.zehn --name monoprogram --240x320-support true
	make-prg monoprogram.zehn $@
	python3 -c 'from pathlib import Path; b=Path("$@").read_bytes(); m=b"MONOPROG_SLOT_V1"+bytes(512); assert b.count(m)==1, "missing unique patch slot"'

mono_installer.o: mono_installer.c
	$(CC) -Wall -Wextra -Os -marm -c $< -o $@
mono_installer.elf: mono_installer.o
	nspire-ld $< -o $@
MonoInstallerLoader.tns: mono_installer.elf
	genzehn --input $< --output mono_installer.zehn --name monoinstaller --240x320-support true
	make-prg mono_installer.zehn $@
