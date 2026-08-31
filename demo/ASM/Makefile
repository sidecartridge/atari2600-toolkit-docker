# This Makefile runs on the host and drives the toolkit through vcs2600,
# following the toolkit philosophy: project orchestration stays on the host,
# the cross tools live in the container.

VCS2600 = vcs2600
DASM_INCLUDES = /usr/local/share/dasm/machines/atari2600
BDIR = build
SDIR = src
OUT = $(BDIR)/hello.bin

.PHONY: build
build:
	@mkdir -p $(BDIR)
	$(VCS2600) dasm $(SDIR)/hello.asm -I$(DASM_INCLUDES) -f3 -o$(OUT) -l$(BDIR)/hello.lst -s$(BDIR)/hello.sym

.PHONY: clean
clean:
	rm -rf $(BDIR)
