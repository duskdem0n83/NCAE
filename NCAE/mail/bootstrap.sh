#!/usr/bin/env bash
set -euo pipefail
sudo dnf -y install git postfix
sudo systemctl enable postfix
echo "Mail bootstrap done. Configure Postfix and set IP 192.168.88.30 per README."
