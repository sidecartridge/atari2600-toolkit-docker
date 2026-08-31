# This Makefile runs on the host and drives the toolkit through vcs2600,
# following the toolkit philosophy: project orchestration stays on the host,
# the cross tools live in the container.
#
# Note: the LLVM-MOS toolchain is only available in the x86_64 image.

VCS2600 = vcs2600
BDIR = build
SDIR = src
OUT = $(BDIR)/hello.bin

.PHONY: build
build:
	@mkdir -p $(BDIR)
	$(VCS2600) mos-atari2600-4k-clang -Os -o $(OUT) $(SDIR)/hello.c

.PHONY: clean
clean:
	rm -rf $(BDIR)
