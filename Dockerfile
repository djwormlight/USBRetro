FROM docker.io/debian:buster-slim

# Use archived repos for EOL Debian buster
RUN sed -i \
    -e 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' \
    -e 's|http://deb.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
    -e 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
    /etc/apt/sources.list \
 && printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/99no-check-valid-until \
 && apt-get -o Acquire::Check-Valid-Until=false update

ARG UID=1000
ARG GID=1000
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    build-essential cmake git \
    gcc-arm-none-eabi libnewlib-arm-none-eabi libstdc++-arm-none-eabi-newlib \
    python3 python3-pip \
    vim \
    gdb gdbserver gdb-multiarch \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -g ${GID} dev && useradd -m -u ${UID} -g ${GID} dev
ENV USER=dev HOME=/home/dev
RUN mkdir -p /home/dev/workspace/USBRetro && chown -R ${UID}:${GID} /home/dev

USER dev
WORKDIR /home/dev/workspace

RUN git clone --branch 1.5.1 https://github.com/raspberrypi/pico-sdk.git
ENV PICO_SDK_PATH=/home/dev/workspace/pico-sdk

WORKDIR /home/dev/workspace/pico-sdk
RUN git submodule update --init lib/tinyusb
WORKDIR /home/dev/workspace/pico-sdk/lib/tinyusb
RUN git checkout 4b3b401ce

WORKDIR /home/dev/workspace/USBRetro

CMD ["/bin/bash"]