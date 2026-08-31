# Download base image ubuntu 24.04
FROM ubuntu:24.04 AS base_os

# ---- Toolchain build dependencies (build stages only) ----
FROM base_os AS build_tools
RUN \
  apt-get -y update && \
  DEBIAN_FRONTEND=noninteractive apt-get -y install \
  build-essential flex curl ca-certificates xz-utils && \
  rm -rf /var/lib/apt/lists/*

# ---- Build DASM (6502 macro assembler) from the official release sources ----
# Also keeps the machine support files (vcs.h / macro.h) shipped with DASM.
FROM build_tools AS dasm
ARG DASM_VERSION=2.20.17
WORKDIR /tmp
RUN \
  curl -L https://github.com/dasm-assembler/dasm/archive/refs/tags/v${DASM_VERSION}.tar.gz \
    --output dasm.tar.gz && \
  tar -xzf dasm.tar.gz && \
  cd dasm-${DASM_VERSION} && \
  make && \
  mkdir -p /opt/dasm/bin /opt/dasm/machines && \
  cp bin/dasm bin/ftohex /opt/dasm/bin/ && \
  cp -r machines/. /opt/dasm/machines/ && \
  cd .. && \
  rm -rf dasm*

# ---- Build DiStella (Atari 2600 ROM disassembler) ----
FROM build_tools AS distella
ARG DISTELLA_COMMIT=1015ae53b2d222320eb706c220186305fcac55dd
WORKDIR /tmp
RUN \
  curl -L https://github.com/johnkharvey/distella/archive/${DISTELLA_COMMIT}.tar.gz \
    --output distella.tar.gz && \
  tar -xzf distella.tar.gz && \
  cd distella-${DISTELLA_COMMIT} && \
  make linux && \
  strip distella && \
  mkdir -p /opt/distella && \
  cp distella /opt/distella/ && \
  cd .. && \
  rm -rf distella*

# ---- Build batari Basic (high-level 2600 language + display kernels) ----
FROM build_tools AS batari_basic
ARG BB_COMMIT=efd6dcd319c31a5e37afb00d47c981105998d924
WORKDIR /tmp
RUN \
  curl -L https://github.com/batari-Basic/batari-Basic/archive/${BB_COMMIT}.tar.gz \
    --output batari-basic.tar.gz && \
  tar -xzf batari-basic.tar.gz && \
  cd batari-Basic-${BB_COMMIT} && \
  make && \
  mkdir -p /opt/batari-basic && \
  cp 2600basic preprocess postprocess optimize bbfilter /opt/batari-basic/ && \
  cp 2600basic.sh 2600basic.native.sh /opt/batari-basic/ && \
  chmod +x /opt/batari-basic/2600basic.sh /opt/batari-basic/2600basic.native.sh && \
  cp -r includes /opt/batari-basic/includes && \
  cp release.dat LICENSE.txt README.txt /opt/batari-basic/ && \
  cd .. && \
  rm -rf batari*

# ---- LLVM-MOS SDK (modern C/C++ toolchain, prebuilt for x86_64 only) ----
FROM build_tools AS llvm_mos
ARG LLVM_MOS_VERSION=v23.1.0
RUN \
  mkdir -p /opt/llvm-mos && \
  if [ "$(uname -m)" = "x86_64" ]; then \
    curl -L https://github.com/llvm-mos/llvm-mos-sdk/releases/download/${LLVM_MOS_VERSION}/llvm-mos-linux.tar.xz \
      --output /tmp/llvm-mos.tar.xz && \
    tar -xJf /tmp/llvm-mos.tar.xz -C /opt/llvm-mos --strip-components=1 && \
    rm /tmp/llvm-mos.tar.xz; \
  else \
    echo "LLVM-MOS SDK has no prebuilt binaries for $(uname -m); skipping."; \
  fi

# ---- Runtime image ----
FROM base_os AS runtime
RUN \
  apt-get -y update && \
  DEBIAN_FRONTEND=noninteractive apt-get -y install \
  cc65 python3 python-is-python3 && \
  rm -rf /var/lib/apt/lists/*

COPY --from=dasm /opt/dasm/bin/ /usr/local/bin/
COPY --from=dasm /opt/dasm/machines/ /usr/local/share/dasm/machines/
COPY --from=distella /opt/distella/distella /usr/local/bin/distella
COPY --from=batari_basic /opt/batari-basic/ /opt/batari-basic/
COPY --from=llvm_mos /opt/llvm-mos/ /opt/llvm-mos/

# batari Basic prefers a dasm binary living in its own folder
RUN ln -s /usr/local/bin/dasm /opt/batari-basic/dasm

COPY ./entrypoint.sh /entrypoint.sh
RUN ["chmod", "+x", "/entrypoint.sh"]

ARG VERSION=dev
RUN echo "${VERSION}" > /etc/atari2600-toolkit-version

# Set environment variables.
ENV bB=/opt/batari-basic
ENV DASM_MACHINES=/usr/local/share/dasm/machines
ENV PATH=/opt/llvm-mos/bin:/opt/batari-basic:${PATH}

# Define working directory.
WORKDIR /workspace

ENTRYPOINT ["/entrypoint.sh"]
