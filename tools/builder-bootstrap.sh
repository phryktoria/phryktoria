#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Outis Labs
# SPDX-License-Identifier: MIT
#
# One-time setup of a fresh Ubuntu 24.04 build server. Run as root on the
# builder (tools/remote-build.sh up does this automatically on first boot).
# The builder holds no credentials: it clones the public repository
# anonymously and never carries production keys (docs/release-process.md).
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update -q
# Yocto (scarthgap-era) host dependencies + session tooling
apt-get install -yq \
  build-essential chrpath cpio debianutils diffstat file gawk gcc git \
  iputils-ping libacl1 liblz4-tool locales python3 python3-git \
  python3-jinja2 python3-pexpect python3-pip python3-subunit python3-venv \
  socat texinfo unzip wget xz-utils zstd \
  tmux rsync

locale-gen en_US.UTF-8
update-locale LANG=en_US.UTF-8

# kas in its own venv, on PATH for all users
if [ ! -x /opt/kas/bin/kas ]; then
  python3 -m venv /opt/kas
  /opt/kas/bin/pip install --quiet kas
  ln -sf /opt/kas/bin/kas /usr/local/bin/kas
fi

# Build tree layout; caches under /build persist into snapshots
mkdir -p /build/logs
if [ -d /build/phryktoria/.git ]; then
  git -C /build/phryktoria pull --ff-only
else
  git clone https://github.com/phryktoria/phryktoria.git /build/phryktoria
fi

# Key-only SSH, belt and braces (cloud images default to this already)
install -m 0644 /dev/stdin /etc/ssh/sshd_config.d/99-key-only.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
EOF
systemctl reload ssh || systemctl reload sshd || true

echo "bootstrap complete: $(kas --version 2>&1 | head -1); repo at /build/phryktoria"
