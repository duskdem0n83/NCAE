#!/usr/bin/env bash
set -euo pipefail
sudo dnf -y install git mariadb-server
sudo systemctl enable mariadb
echo "Database bootstrap done. Run mysql_secure_installation and set IP 192.168.88.40 per README."
