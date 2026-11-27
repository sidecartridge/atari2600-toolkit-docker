#!/bin/bash

if [ -x "$(command -v docker)" ]; then
    echo "Docker is installed..."
else
    echo "Docker not installed. Please install Docker first and then run this script again."
    exit 1
fi

if [ -z "${DOCKER_ACCOUNT}" ]; then
    DOCKER_ACCOUNT=logronoide
fi
VCS2600_IMAGE_TAG=$1
if [ $# -eq 0 ]; then
    echo "No version supplied. Using latest version."
    VCS2600_IMAGE_TAG="latest"
fi
ARCH=$(arch)
if [ "${ARCH}" = "i386" ]; then
    ARCH="x86_64"
fi
if [ "${ARCH}" = "aarch64" ]; then
    ARCH="arm64"
fi

THEDOCKER="${DOCKER_ACCOUNT}/atari2600-toolkit-docker-${ARCH}:${VCS2600_IMAGE_TAG}"
echo "Pulling image ${THEDOCKER}..."
if ! docker pull "${THEDOCKER}"; then
    if docker image inspect "${THEDOCKER}" > /dev/null 2>&1; then
        echo "WARNING: could not pull ${THEDOCKER}; using the local image with that tag."
    else
        echo "ERROR: could not pull ${THEDOCKER} and no local image with that tag exists."
        echo "Check the version tag, the DOCKER_ACCOUNT value and your network connection. vcs2600 was NOT installed."
        exit 1
    fi
fi

echo "Installing the command vcs2600 in /usr/local/bin. Please enter your root password if prompted..."
cat << EOF > /usr/local/bin/vcs2600
#!/bin/bash
if [ -z "\${DOCKER_ACCOUNT}" ]; then
    DOCKER_ACCOUNT="${DOCKER_ACCOUNT}"
fi
if [ -z "\${VCS2600_IMAGE_TAG}" ]; then
    VCS2600_IMAGE_TAG="${VCS2600_IMAGE_TAG}"
fi
if [ -z "\${VCS2600_WORKING_FOLDER}" ]; then
    VCS2600_WORKING_FOLDER=\$(pwd)
    if [ "\${VCS2600_QUIET}" != "1" ]; then
        echo "VCS2600_WORKING_FOLDER is empty: using \${VCS2600_WORKING_FOLDER} as absolute path to source code working folder."
    fi
elif [ "\${VCS2600_QUIET}" != "1" ]; then
    echo "VCS2600_WORKING_FOLDER is set: using \${VCS2600_WORKING_FOLDER} as absolute path to source code working folder."
fi
THEDOCKER="\${DOCKER_ACCOUNT}/atari2600-toolkit-docker-${ARCH}:\${VCS2600_IMAGE_TAG}"
THEUSER=\$(id -u)
THEGROUP=\$(id -g)
TTY_FLAG="-it"
if [ "\${VCS2600_NO_TTY}" = "1" ]; then
    TTY_FLAG=""
fi
docker run --platform linux/${ARCH} \${TTY_FLAG} --rm -v "\${VCS2600_WORKING_FOLDER}":'/workspace' --user "\${THEUSER}:\${THEGROUP}" \${THEDOCKER} "\$@"
EOF

chmod +x /usr/local/bin/vcs2600
