# This Makefile runs on the host and drives the toolkit through vcs2600,
# following the toolkit philosophy: project orchestration stays on the host,
# the cross tools live in the container.

VCS2600 = vcs2600

.PHONY: build
build:
	$(VCS2600) bb hello.bas

.PHONY: clean
clean:
	rm -f hello.bas.bin hello.bas.asm hello.bas.lst hello.bas.sym bB.asm includes.bB 2600basic_variable_redefs.h
