#!/usr/bin/env bash
set -euo pipefail
# Ubuntu web server — base packages for HTTP/TLS practice
sudo apt update
sudo apt install -y git curl nginx
echo "Web server bootstrap done. Configure nginx and set static IP per README.md"
