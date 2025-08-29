FROM docker.io/debian:buster-slim

# Use archived repos for EOL Debian buster
RUN sed -i \
    -e 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' \
    -e 's|http://deb.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
    -e 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
    /etc/apt/sources.list \
 && printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/99no-check-valid-until \
 && apt-get -o Acquire::Check-Valid-Until=false update

ARG DEBIAN_FRONTEND=noninteractive
RUN apt update
RUN apt install -y build-essential cmake git
RUN apt install -y gcc-arm-none-eabi libnewlib-arm-none-eabi libstdc++-arm-none-eabi-newlib
RUN apt install -y python3 python3-pip
RUN apt install -y vim

RUN apt autoremove && apt clean

ARG UID=1000
ARG GID=1000
RUN groupadd -g ${GID} dev && useradd -m -u ${UID} -g ${GID} dev
ENV USER=dev HOME=/home/dev
RUN mkdir -p /home/dev/workspace/USBRetro && chown -R ${UID}:${GID} /home/dev
WORKDIR /home/dev/workspace

USER dev

RUN git clone --branch 1.5.1 https://github.com/raspberrypi/pico-sdk.git
ENV PICO_SDK_PATH=/home/dev/workspace/pico-sdk
WORKDIR /home/dev/workspace/pico-sdk/lib/tinyusb
RUN git submodule init
RUN git submodule update
RUN git checkout 4b3b401ce

WORKDIR /home/dev/workspace/USBRetro
COPY --chown=${UID}:${GID} . .
RUN git submodule update --init

WORKDIR /home/dev/workspace/USBRetro/src

CMD ["/bin/bash"]
