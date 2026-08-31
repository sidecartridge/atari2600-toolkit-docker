# AGENTS.md — Atari 2600 Toolkit Docker

Quick notes for anyone hacking on this repo:

## Repo overview
- **Purpose:** Provides the `vcs2600` CLI + Docker images for Atari 2600 cross-development (DASM, cc65, LLVM-MOS, batari Basic, DiStella, Python).
- **Sibling project:** [atarist-toolkit-docker](https://github.com/sidecartridge/atarist-toolkit-docker) — same architecture and conventions; keep the two aligned.
- **Images:** Per-arch builds (x86_64 + arm64) tagged by version, date, and `latest`. LLVM-MOS is x86_64-only (no upstream arm64 Linux binaries).
- **Installers:** `install/install_atari2600_toolkit_docker.sh` (Unix) and `.cmd` (Windows) generate the `vcs2600` helper on the host.

## Architecture
- The image has an ENTRYPOINT (`entrypoint.sh`) that `exec "$@"`s the requested tool; `vcs2600` on the host mounts the project dir at `/workspace`, passes host UID/GID, and removes the container after each command.
- Deliberately NOT in the image: emulators (Stella/Gopher2600 run on the host), `make`, git, editors. Host Makefiles orchestrate builds by calling `vcs2600 <tool>`.
- Toolchain sources are pinned in the Dockerfile via ARGs (DASM_VERSION, DISTELLA_COMMIT, BB_COMMIT, LLVM_MOS_VERSION).

## Key env vars in scripts
- `DOCKER_ACCOUNT` (default `logronoide`) controls image destination.
- `VCS2600_IMAGE_TAG` selects the image tag (avoid generic names like VERSION to prevent OS env clashes).
- `VCS2600_WORKING_FOLDER` mounts host source dir; `VCS2600_QUIET` and `VCS2600_NO_TTY` control wrapper behavior.

## Useful commands
```bash
# Build the image locally
make build

# Build + push (needs DOCKERHUB creds)
make DOCKER_ACCOUNT=<you> publish

# Re-generate installers
make release

# Tag release (pushes v<version> and latest tags, which triggers publish.yml)
make tag
```

Document any major decisions or gotchas here so future agents ramp quickly.
