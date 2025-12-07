# Лёгкий контейнер с нужными тулзами: qemu, python, node, playwright, curl, git
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl wget git bash coreutils procps \
    python3 python3-pip python3-venv \
    nodejs npm \
    qemu-system-arm qemu-system-misc \
    openssh-client \
    xvfb \
    && rm -rf /var/lib/apt/lists/*

# Обновим pip (совмещённый окружением)
RUN python3 -m pip install --no-cache-dir --upgrade pip

# Playwright установится на этапе pipeline (npx playwright install --with-deps)
WORKDIR /workspace
