# Atari 2600 development toolkit docker image
A Docker image with the tools to develop Atari 2600 software in a modern environment.

[![Test](https://github.com/sidecartridge/atari2600-toolkit-docker/workflows/Test/badge.svg)](https://github.com/sidecartridge/atari2600-toolkit-docker/actions?query=workflow%3ATest) [![Deploy](https://github.com/sidecartridge/atari2600-toolkit-docker/workflows/Publish/badge.svg)](https://github.com/sidecartridge/atari2600-toolkit-docker/actions?query=workflow%3APublish)

## Introduction

Welcome to the Atari 2600 cross compiling docker image! This image has been created to provide modern developers with an easy and convenient way to write code for the Atari 2600 (VCS), the legendary game console released in 1977.

It is the sibling of the [Atari ST development toolkit docker image](https://github.com/sidecartridge/atarist-toolkit-docker) and follows the same philosophy: you do not "enter a Docker environment" to work; instead you use the tools through a single host command, `vcs2600`. The command mounts your project folder into a disposable container, runs the requested tool with your own user and group id, and destroys the container afterwards. Your files stay on your machine, owned by you.

The image bundles every major command line development path for the Atari 2600:

```
Assembly            Traditional C       Modern C/C++          High-level
  DASM                cc65 / cl65         LLVM-MOS / Clang      batari Basic
    ↓                   ↓                   ↓                     ↓
   ROM                 ROM                 ROM                 generated asm + kernel
                                                                  ↓
                                                                 DASM
                                                                  ↓
                                                                 ROM
```

## Tools available

- [`dasm`](https://github.com/dasm-assembler/dasm) is the classic macro assembler for the 6502 family and the de facto standard assembler of the Atari 2600 homebrew scene. The image also ships the standard VCS support files `vcs.h` (TIA/RIOT register definitions) and `macro.h` (common macros such as `CLEAN_START`) in `/usr/local/share/dasm/machines/atari2600`. The `ftohex` companion tool is included as well.

- [`cc65`](https://cc65.github.io/) is the established C cross development package for 6502 systems: the `cc65` compiler, the `cl65` compile-and-link driver, the `ca65` assembler, the `ld65` linker and the `da65` disassembler, together with the Atari 2600 runtime, startup code and linker configuration (`-t atari2600`).

- [`LLVM-MOS SDK`](https://github.com/llvm-mos/llvm-mos-sdk) is a modern LLVM/Clang-based C/C++ toolchain for MOS 6502 targets. The image includes the Atari 2600 platform targets: `mos-atari2600-4k-clang` for standard 4K cartridges and `mos-atari2600-3e-clang` for the TigerVision 3E bankswitched format. **Note: LLVM-MOS publishes prebuilt Linux binaries for x86_64 only, so this toolchain is present only in the x86_64 image.** On Apple Silicon or other arm64 hosts you can still use it by running the x86_64 image under emulation (`DOCKER_ACCOUNT` and the installer make this easy — see below).

- [`batari Basic`](https://github.com/batari-Basic/batari-Basic) is a BASIC-like language that cross compiles to Atari 2600 ROMs. It is not an interpreter: your BASIC source is compiled to 6502 assembly, combined with a prewritten, cycle-exact display kernel, and assembled with DASM into a normal ROM. It is by far the easiest way to start writing 2600 games, because the kernel takes care of the hardest part of 2600 programming: racing the beam.

- [`distella`](https://github.com/johnkharvey/distella) is the Atari 2600 specific ROM disassembler. It understands the VCS register names, distinguishes code from data with tracing routines, and produces source that is usually reassemblable without human intervention.

- [`Python 3`](https://www.python.org/) in case you want to write helper scripts to automate your development process: sprite and playfield converters, asset generators, ROM inspection tools, and so on.

These tools are all included in the docker image and are ready to use out of the box, making it easy for you to get started writing code for the Atari 2600.

### What is deliberately NOT in the image

Following the same separation as the Atari ST toolkit — where the cross toolchain lives in the container and [Hatari](https://hatari.tuxfamily.org/) runs natively on the host — this image contains no emulator, no GUI tools, no IDE, no editors and no project orchestration tools:

- **Emulators**: run [Stella](https://stella-emu.github.io/) (the reference emulator with an excellent debugger) or [Gopher2600](https://github.com/JetSetIlly/Gopher2600) natively on your host. Your host GUI, audio and input will always work better than anything forwarded out of a container.
- **`make`, Git, editors**: project orchestration belongs on the host. Your host Makefiles simply invoke `vcs2600 dasm ...`, `vcs2600 cl65 ...` and friends (see the demo folder).

```
vcs2600 dasm ...
        │
        ▼
    game.bin
        │
        ├──────────► Stella (native GUI debugger on the host)
        │
        └──────────► real Atari 2600 / flashable cartridge
```

## Prerequisites

In order to run a container image, a user will need to have the following:

- A host machine: This is the physical computer or virtual machine where the container will be run. The host machine must be running an operating system that supports the use of containers, such as Linux, MacOS or Windows.

- Container runtime: This is software that is responsible for running and managing containers on the host machine. Popular container runtimes include Docker and containerd. You can learn [how to install the Docker Desktop in its site](https://docs.docker.com/engine/install/).

- A command line interface (CLI): This is a tool that allows the user to interact with the host machine and container runtime using text-based commands. The CLI is typically used to manage and control containers, including pulling images, running containers, and viewing container logs.

## How to install the docker image

### Automated installation
The installation process will start executing the following script:

**For Linux, MacOS or RPi**
```
curl -sL https://github.com/sidecartridge/atari2600-toolkit-docker/releases/download/latest/install_atari2600_toolkit_docker.sh | bash
```
or as sudo
```
sudo bash -c "$(curl -sL https://github.com/sidecartridge/atari2600-toolkit-docker/releases/download/latest/install_atari2600_toolkit_docker.sh)"
```
**For Windows**
```
Download and run the native installer:
https://github.com/sidecartridge/atari2600-toolkit-docker/releases/download/latest/install_atari2600_toolkit_docker.cmd
```

### Manual installation
The developer can download manually the installation scripts from:
- [install_atari2600_toolkit_docker.sh](https://github.com/sidecartridge/atari2600-toolkit-docker/releases/download/latest/install_atari2600_toolkit_docker.sh)
- [install_atari2600_toolkit_docker.cmd](https://github.com/sidecartridge/atari2600-toolkit-docker/releases/download/latest/install_atari2600_toolkit_docker.cmd)

Once the script is downloaded, the developer can execute it in the terminal of the Operating System.

**For Linux, MacOS, RPi**
```
chmod +x install_atari2600_toolkit_docker.sh
sudo bash -c ./install_atari2600_toolkit_docker.sh
```
**For Windows**
```
Run install_atari2600_toolkit_docker.cmd from a Command Prompt.
```

### What the installation script does

The script will perform two actions:

1. Download the latest version of the Atari 2600 development toolkit docker image for your ARCH from the Docker Hub and install it in the available list of images in your Docker runtime.

2. Install the script `vcs2600` in the PATH of your machine. To access the commands of the image the developer will only need to invoke `vcs2600`.

## How to verify that the image is properly configured

Open a terminal in your Operating System, and enter the following command:

```
vcs2600
VCS2600_WORKING_FOLDER is empty: using /current/path as absolute path to source code working folder.
```

followed by a short summary of the tools available in the image. If you see that, congratulations! You have successfully installed the Atari 2600 development toolkit docker image. The first message means that the optional environment variable with the working folder of your project is missing. We will explain below how to configure it.

### Optional runtime flags

- `VCS2600_QUIET`: Suppresses the informational message about `VCS2600_WORKING_FOLDER` so non-interactive scripts stay clean. Set it to `1` in your shell profile if you prefer silent startup.
- `VCS2600_NO_TTY`: Removes the `-it` flags from the underlying `docker run` call. Set to `1` when running `vcs2600` from automation that has no TTY available (CI pipelines, cron, AI agents, etc.).

### Building your own docker image

You will need a docker environment, space and a decent processor. If you plan to publish or tag images under your own Docker Hub account, pass your account via `DOCKER_ACCOUNT`, otherwise the default `logronoide` account will be used.

```
git clone git@github.com:sidecartridge/atari2600-toolkit-docker.git
cd atari2600-toolkit-docker
make DOCKER_ACCOUNT=myaccount clean build release
```

And if successful you will find the installer scripts in **target/release/install_atari2600_toolkit_docker.sh** and **target/release/install_atari2600_toolkit_docker.cmd**, plus a docker image, for example:
```
docker images
REPOSITORY                                     TAG       IMAGE ID       CREATED          SIZE
myaccount/atari2600-toolkit-docker-arm64      1.0.0     650b5a8d8b13   2 hours ago      ...
myaccount/atari2600-toolkit-docker-arm64      latest    650b5a8d8b13   2 hours ago      ...
myaccount/atari2600-toolkit-docker-x86_64     latest    7496991add79   6 minutes ago    ...
```

Local builds tag the current version and `latest`. Date-suffixed tags are created by `make tag-images` or `make publish`.

so install this script
```
sudo bash -c target/release/install_atari2600_toolkit_docker.sh
```
On Windows, run:
```
target/release/install_atari2600_toolkit_docker.cmd
```

Extensions are `x86_64` for builds targeting 64-bit AMD/Intel x86 platforms and `arm64` for 64-bit ARM platforms, including M-series Macs and Raspberry Pi.

The Publish workflow builds and pushes both `x86_64` and `arm64` images.

### Installing a specific version and/or custom build

By default, the `latest` version will be installed, but if you would like to install a specific version you can specify this as a parameter, for example to install version `1.2.3`:

```
sudo bash -c ./install_atari2600_toolkit_docker.sh 1.2.3
```

To install a custom build from your own Docker repository, you can use the following syntax, replacing `myaccount` with your own:

```
sudo DOCKER_ACCOUNT=myaccount bash -c ./install_atari2600_toolkit_docker.sh
```

And you can of course combine both to install a specific version of your own Docker repository:

```
sudo DOCKER_ACCOUNT=myaccount bash -c ./install_atari2600_toolkit_docker.sh 1.2.3
```

## Start using the Atari 2600 development toolkit docker image

### Default working folder

The Docker image guarantees that all the needed tools and dependencies are in one place and managed by the container. The container has its own file system, and the files that are created in the container are not accessible from the host machine, so the Atari 2600 development toolkit docker image mounts a folder of the host machine inside the container (as `/workspace`). This folder will be the working folder of your project.

When you run the command `vcs2600` you will have full access to an Atari 2600 development environment running inside the container. `vcs2600` passes your user and group id down to the docker container. This should ensure files created by the docker will be owned by you after the container exits.

By default, the Atari 2600 development toolkit docker image automatically sets the current folder as the working folder of your project whenever you run `vcs2600`.

### Configuring a fixed working folder

If you prefer, you can override the default behavior by setting the environment variable `VCS2600_WORKING_FOLDER` to the absolute path of the folder where your source code is located. If this environment variable is set, the Atari 2600 development toolkit docker image will always use this folder as the working folder of your project, regardless of where you run the `vcs2600` command from.

#### Example

If you have a project in the folder `/home/user/my-vcs-game`, you can set the environment variable `VCS2600_WORKING_FOLDER` to the value `/home/user/my-vcs-game`:

```
export VCS2600_WORKING_FOLDER=/home/user/my-vcs-game
```
or
```
cd /home/user/my-vcs-game
export VCS2600_WORKING_FOLDER=`pwd`
```

### Set up a new assembly project (DASM)

Copy the following code into a file called `hello.asm` in your working folder. It is the classic "rainbow" effect: every visible scanline gets a different background color:

```asm
        processor 6502
        include "vcs.h"
        include "macro.h"

        seg code
        org $F000

Reset
        CLEAN_START

StartFrame
        lda #2
        sta VSYNC
        REPEAT 3
        sta WSYNC
        REPEND
        lda #0
        sta VSYNC

        ldx #37
VerticalBlank
        sta WSYNC
        dex
        bne VerticalBlank
        lda #0
        sta VBLANK

        ldx #192
Visible
        stx COLUBK
        sta WSYNC
        dex
        bne Visible

        lda #2
        sta VBLANK
        ldx #30
Overscan
        sta WSYNC
        dex
        bne Overscan

        jmp StartFrame

        org $FFFC
        .word Reset
        .word Reset
```

And now run the following command to assemble it into a 4K ROM:

```
vcs2600 dasm hello.asm -I/usr/local/share/dasm/machines/atari2600 -f3 -ohello.bin -lhello.lst -shello.sym
```

The `-I` flag points DASM at the `vcs.h` and `macro.h` support files shipped with the image, so you do not need to copy them into every project (although you can, of course, keep project-local copies instead). Open `hello.bin` with Stella on your host and enjoy the rainbow.

### Set up a new C project (cc65)

Copy the following code into a file called `hello.c` in your working folder:

```c
#include <atari2600.h>

int main(void)
{
    unsigned char color = 0;

    while (1) {
        TIA.colubk = ++color;
    }

    return 0;
}
```

And now run the following command to compile it into a ROM:

```
vcs2600 cl65 -t atari2600 -O -o hello.a26 hello.c
```

cc65 brings its own Atari 2600 runtime, startup code and linker configuration, so a single `cl65` invocation takes you from C source to a runnable ROM.

### Set up a new C/C++ project (LLVM-MOS)

The same program compiles with the modern LLVM/Clang toolchain (x86_64 image only):

```
vcs2600 mos-atari2600-4k-clang -Os -o hello.bin hello.c
```

For TigerVision 3E bankswitched cartridges use `mos-atari2600-3e-clang` instead. The LLVM-MOS SDK also ships `<atari2600.h>` (compatible with the cc65 header), plus TIA/RIOT definitions and helper libraries for the platform.

### Set up a new batari Basic project

Copy the following code into a file called `game.bas` in your working folder:

```basic
 player0x = 76 : player0y = 45
 COLUP0 = 28

 player0:
 %00111100
 %01000010
 %10100101
 %10000001
 %10100101
 %10011001
 %01000010
 %00111100
end

main
 if joy0left then player0x = player0x - 1
 if joy0right then player0x = player0x + 1
 if joy0up then player0y = player0y - 1
 if joy0down then player0y = player0y + 1
 drawscreen
 goto main
```

And now compile it:

```
vcs2600 bb game.bas
```

This runs the full batari Basic pipeline (preprocess → compile → kernel + runtime → DASM) and writes `game.bas.bin`, a normal Atari 2600 ROM, next to your source, along with the generated assembly in `game.bas.asm` so you can see what code was produced. `bb` is a friendly alias for `2600basic.native.sh`; both work.

### Disassemble a ROM (DiStella)

```
vcs2600 distella -pafs game.bas.bin > game.asm
```

DiStella understands the VCS register names, separates code from data and produces source intended to be reassemblable with DASM.

### Run helper scripts (Python)

```
vcs2600 python tools/generate_playfield.py
```

### Get a shell inside the container

Only when you actually need to debug the environment itself:

```
vcs2600 bash
```

## The demo folder

In the demo folder of the github repository you can find one example for each development path supported by the toolkit. To run the examples, you need to clone the repository first:

```
git clone git@github.com:sidecartridge/atari2600-toolkit-docker.git
```

Navigate to the different projects inside the `demo` folder and execute `make` **on the host**; each Makefile drives the toolkit through `vcs2600`. If you have previously set `VCS2600_WORKING_FOLDER`, run `unset VCS2600_WORKING_FOLDER` to ensure that `vcs2600` uses the current directory.

Currently we have ASM (DASM), C\_CC65, C\_LLVMMOS and BASIC (batari Basic) demos.

### ASM
```
pushd demo/ASM
make
popd
```
Produces `build/hello.bin`, the rainbow demo, plus a listing and a symbol file.

### C_CC65
```
pushd demo/C_CC65
make
popd
```
Produces `build/hello.a26`.

### C_LLVMMOS
```
pushd demo/C_LLVMMOS
make
popd
```
Produces `build/hello.bin` (x86_64 image only).

### BASIC
```
pushd demo/BASIC
make
popd
```
Produces `hello.bas.bin`, a joystick-controlled sprite, and `hello.bas.asm`, the generated assembly.

All the resulting ROMs can be opened directly with [Stella](https://stella-emu.github.io/) on your host, or flashed to a cartridge for real hardware.

## References

* [Atari ST development toolkit docker image](https://github.com/sidecartridge/atarist-toolkit-docker), the sibling project this toolkit is modeled on
* [DASM macro assembler](https://dasm-assembler.github.io/)
* [cc65 cross development package](https://cc65.github.io/)
* [LLVM-MOS SDK](https://github.com/llvm-mos/llvm-mos-sdk)
* [batari Basic](https://github.com/batari-Basic/batari-Basic)
* [DiStella](https://github.com/johnkharvey/distella)
* [Stella emulator](https://stella-emu.github.io/)
* [Gopher2600 emulator](https://github.com/JetSetIlly/Gopher2600)
* [AtariAge 2600 programming forum](https://forums.atariage.com/forum/50-atari-2600-programming/), the home of the homebrew community

## Contribute

Thank you for your interest in contributing to this repository! We welcome and appreciate contributions from the community. Here are a few ways you can contribute:

- Report bugs: If you find a bug in the code, please let us know by opening an issue. Be sure to include details about the error, how to reproduce it, and any possible workarounds.

- Suggest new features: Have an idea for a new feature or improvement? We'd love to hear about it. Open an issue to start a discussion.

- Contribute code: If you're a developer and want to contribute code to this project, here are a few steps to get started:
    * Fork the repository and clone it to your local machine.
    * Create a new branch for your changes.
    * Make your changes, including tests to cover your changes.
    * Run the tests to ensure everything is working.
    * Commit your changes and push them to your fork.
    * Open a pull request to this repository.

- Write documentation: If you're not a developer, you can still contribute by writing documentation, such as improved usage examples or tutorials.

- Share feedback: Even if you don't have any specific changes in mind, we welcome your feedback and thoughts on the project. You can share your feedback by opening an issue or by joining the repository's community.

We appreciate any and all contributions, and we'll do our best to review and respond to your submissions in a timely manner.

## License
This project is licensed under the GNU General Public License v3.0. See the [LICENSE](LICENSE) file for details.
