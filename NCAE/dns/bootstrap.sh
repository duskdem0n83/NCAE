#!/usr/bin/env bash
set -euo pipefail
sudo dnf -y install git bind bind-utils
sudo systemctl enable --now named 2>/dev/null || true
echo "DNS bootstrap done. Harden named and set IP 192.168.88.20 per README."
