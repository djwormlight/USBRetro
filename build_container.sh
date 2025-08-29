#!/bin/bash

git submodule sync --recursive
git submodule update --init --recursive

podman build \
  --build-arg UID="$(id -u)" \
  --build-arg GID="$(id -g)" \
  -t jb-devcontainer-usbretro_development .
