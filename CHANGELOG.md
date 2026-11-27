# Changelog

## v1.0.0 (2026-11-27) - release

### Features
- First public release, modeled on the [Atari ST development toolkit docker image](https://github.com/sidecartridge/atarist-toolkit-docker).
- Docker image (Ubuntu 24.04, x86_64 + arm64) bundling the major command line Atari 2600 development paths:
  - DASM 2.20.17 with the standard VCS support files (`vcs.h` / `macro.h`) and `ftohex`.
  - cc65 toolchain with the Atari 2600 runtime (`-t atari2600`).
  - LLVM-MOS SDK with the `mos-atari2600-4k-clang` and `mos-atari2600-3e-clang` targets (x86_64 image only; no upstream arm64 binaries).
  - batari Basic 1.9 (native build) with its display kernels and the `bb` alias.
  - DiStella 3.02-SNAPSHOT ROM disassembler.
  - Python 3.
- `vcs2600` host wrapper installed by `install/install_atari2600_toolkit_docker.sh` (Unix) and `.cmd` (Windows): mounts the working folder in `/workspace`, runs the container with the host user/group id, and removes it afterwards.
- `VCS2600_WORKING_FOLDER`, `VCS2600_QUIET`, `VCS2600_NO_TTY`, `VCS2600_IMAGE_TAG` and `DOCKER_ACCOUNT` environment variables, mirroring the ST toolkit conventions.
- Installers stop with an error, without installing `vcs2600`, when the image pull fails and no local image with that tag exists.
- Demo projects for each development path (ASM, C_CC65, C_LLVMMOS, BASIC) driven by host Makefiles.
- Entrypoint uses `exec "$@"` so argument boundaries and signals are handled correctly, and prints a tool summary when invoked without arguments.
