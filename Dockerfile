FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake ninja-build ca-certificates \
        libgl1-mesa-dev libegl1 libgl1-mesa-dri libopengl0 libvulkan-dev \
        libxkbcommon-dev libxkbcommon-x11-0 libx11-xcb1 \
        libxcb-cursor0 libxcb-glx0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 \
        libxcb-randr0 libxcb-render-util0 libxcb-shape0 libxcb-shm0 libxcb-sync1 \
        libxcb-xfixes0 libxcb-xinerama0 libxcb-xkb1 \
        libwayland-client0 libwayland-cursor0 libwayland-egl1 \
        libfontconfig1 libfreetype6 libdbus-1-3 libglib2.0-0t64 \
        fonts-noto-cjk \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=C.UTF-8

# 画面のない環境で測るための仮想ディスプレイ
RUN apt-get update && apt-get install -y --no-install-recommends \
        xvfb \
    && rm -rf /var/lib/apt/lists/*

COPY --from=node:22-bookworm-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=node:22-bookworm-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm

RUN apt-get update && apt-get install -y --no-install-recommends \
        libgtk-3-0t64 libnss3 libnspr4 libasound2t64 libgbm1 libxss1 \
        libatk1.0-0t64 libatk-bridge2.0-0t64 libcups2t64 libdrm2 \
        libxcomposite1 libxdamage1 libxrandr2 libxfixes3 libxshmfence1 \
        libpango-1.0-0 libcairo2 procps \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir /opt/electron && cd /opt/electron && npm init -y >/dev/null \
    && npm install electron@45.5.0 && node node_modules/electron/install.js \
    && chmod -R a+rX /opt/electron
