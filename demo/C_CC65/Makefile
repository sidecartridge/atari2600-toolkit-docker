# This Makefile runs on the host and drives the toolkit through vcs2600,
# following the toolkit philosophy: project orchestration stays on the host,
# the cross tools live in the container.

VCS2600 = vcs2600
BDIR = build
SDIR = src
OUT = $(BDIR)/hello.a26

.PHONY: build
build:
	@mkdir -p $(BDIR)
	$(VCS2600) cl65 -t atari2600 -O -o $(OUT) $(SDIR)/hello.c

.PHONY: clean
clean:
	rm -rf $(BDIR) $(SDIR)/*.o
