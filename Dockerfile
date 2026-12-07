# syntax=docker/dockerfile:1.7

# Flutter Web 3.7.12 development base image.
# This image is intended for containerized development, not production serving.
FROM --platform=$TARGETPLATFORM ubuntu:22.04

ARG FLUTTER_VERSION=3.7.12
ARG FLUTTER_SHA256=898f7f34dcf19353060dfa33ef20e9d674c2c04dc8cc5ddae9d5ff16042dbc2e
ARG DEBIAN_FRONTEND=noninteractive

ENV FLUTTER_HOME=/opt/flutter \
    PUB_CACHE=/home/developer/.pub-cache \
    PATH=/usr/local/bin:/opt/flutter/bin:/home/developer/.pub-cache/bin:${PATH}

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash \
      ca-certificates \
      curl \
      git \
      libglu1-mesa \
      unzip \
      xz-utils \
      zip \
 && rm -rf /var/lib/apt/lists/*

# Install the official Flutter Linux SDK and verify its published checksum.
RUN curl -fsSL --retry 5 --retry-delay 3 --retry-all-errors \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
      -o /tmp/flutter.tar.xz \
 && echo "${FLUTTER_SHA256}  /tmp/flutter.tar.xz" | sha256sum -c - \
 && tar -xf /tmp/flutter.tar.xz -C /opt \
 && rm -f /tmp/flutter.tar.xz \
 && git config --system --add safe.directory /opt/flutter \
 && useradd --create-home --uid 1000 --shell /bin/bash developer \
 && mkdir -p /home/developer/app \
 && printf '%s\n' '#!/bin/sh' 'exec /opt/flutter/bin/flutter --no-version-check "$@"' > /usr/local/bin/flutter \
 && chmod 0755 /usr/local/bin/flutter \
 && chown -R developer:developer /opt/flutter /home/developer

USER developer
WORKDIR /home/developer/app

# Warm the web SDK and avoid first-run downloads inside the container.
RUN flutter config --no-analytics \
 && flutter config --enable-web \
 && flutter precache --web

EXPOSE 8080

# `web-server` does not require Chrome inside the container.
# Mount the Flutter project at /home/developer/app when running it.
CMD ["flutter", "run", "-d", "web-server", "--web-hostname", "0.0.0.0", "--web-port", "8080"]
