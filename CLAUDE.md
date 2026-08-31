# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Purpose

Docker image + `vcs2600` host CLI for Atari 2600 cross-development, modeled closely on the sibling project [atarist-toolkit-docker](https://github.com/sidecartridge/atarist-toolkit-docker) (same architecture, naming and conventions — keep the two aligned when making structural changes).

## Commands

```bash
make build     # Build the docker image for the host arch (tags <account>/atari2600-toolkit-docker-<arch>:<version> and :latest)
make release   # Copy installer scripts to target/release/
make clean     # Remove target/ and local image tags
make tag       # Push v<version> + latest git tags → triggers the Publish workflow
make publish   # Build + push to Docker Hub (needs DOCKERHUB_USERNAME/PASSWORD)
```

- Version lives in `version.txt`; `DOCKER_ACCOUNT` defaults to `logronoide` (override with `make DOCKER_ACCOUNT=...`).
- To smoke-test a tool without the wrapper: `docker run --rm logronoide/atari2600-toolkit-docker-x86_64:latest dasm`.
- Demos (`demo/*/Makefile`) run **on the host** and require the `vcs2600` wrapper installed (or a shim); they invoke the container per tool call. Set `VCS2600_NO_TTY=1` when driving them from non-interactive contexts (CI, agents).

## Architecture

The whole point of the project is the command-container pattern:

1. `install/install_atari2600_toolkit_docker.sh` (Unix) / `.cmd` (Windows) pull the per-arch image and generate a `vcs2600` wrapper on the host.
2. `vcs2600 <tool> <args>` mounts the working folder (cwd or `$VCS2600_WORKING_FOLDER`) at `/workspace`, runs the container with the host UID/GID (`--user`), forwards the command, and removes the container (`--rm`).
3. `entrypoint.sh` inside the image dispatches: no args → help text; `bash`/`shell` → interactive shell; `bb`/`2600bas` → `2600basic.native.sh` (batari Basic pipeline); anything else → `exec "$@"` (preserves argument boundaries and signal handling — do not regress to unquoted `$COMMAND $PARAMETERS`).

The Dockerfile is multi-stage: build stages compile DASM, DiStella and batari Basic from sources pinned via ARGs (`DASM_VERSION`, `DISTELLA_COMMIT`, `BB_COMMIT`, `LLVM_MOS_VERSION`); the runtime stage is Ubuntu 24.04 + apt cc65/python3 + COPYs from the build stages. Key runtime paths baked as ENV: `bB=/opt/batari-basic`, `DASM_MACHINES=/usr/local/share/dasm/machines` (contains `atari2600/vcs.h` + `macro.h`), PATH includes `/opt/llvm-mos/bin` and `/opt/batari-basic`.

Constraints to preserve:
- **LLVM-MOS is x86_64-only** (upstream publishes no Linux arm64 binaries); the `llvm_mos` stage skips the download on other arches and the image must still build and work without it.
- **No emulators, make, git or editors in the image** — deliberate philosophy: emulators (Stella/Gopher2600) and project orchestration run natively on the host; host Makefiles call `vcs2600 <tool>`.
- batari Basic's `2600basic.native.sh` needs `dasm` at `$bB/dasm` (symlinked in the Dockerfile) and writes outputs (`bB.asm`, `<src>.asm/.bin/.lst/.sym`) into the cwd, i.e. `/workspace`.
- Installer env vars are prefixed `VCS2600_` (not generic names) to avoid clobbering host environments; the wrapper contract (`VCS2600_WORKING_FOLDER`, `VCS2600_QUIET`, `VCS2600_NO_TTY`, `VCS2600_IMAGE_TAG`, `DOCKER_ACCOUNT`) mirrors the ST toolkit's `ST_WORKING_FOLDER`/`STCMD_*`.

## Releasing

Bump `version.txt`, update `CHANGELOG.md`, then `make tag`. The Publish workflow (on `v*` tags) builds x86_64 + arm64 via QEMU, pushes to Docker Hub, and uploads the installer scripts to the versioned and `latest` GitHub releases.
