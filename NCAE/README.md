# NCAE lab services

One GitHub repo, **one folder per VM role**. Clone once on each machine (or clone once and use only the subfolder you need).

**Repository:** https://github.com/duskdem0n83/NCAE

## Clone on any VM

```bash
git clone https://github.com/duskdem0n83/NCAE.git
cd NCAE
```

Then open the subfolder for that machine (see table below).

## VMs and subfolders

| VirtualBox VM (suggested name) | Subfolder | OS |
|-------------------------------|-----------|-----|
| `ncae-router` | [`mikrotik-router/`](mikrotik-router/) | MikroTik CHR |
| `ncae-web` | [`web-server/`](web-server/) | Ubuntu 22.04 |
| `ncae-dns` | [`dns/`](dns/) | Rocky Linux 9 |
| `ncae-mail` | [`mail/`](mail/) | Rocky Linux 9 |
| `ncae-db` | [`database/`](database/) | Rocky Linux 9 |
| any Linux guest (optional) | [`trainer/`](trainer/) | Python 3.11+ lab trainer CLI |

Shared lab docs (network, VirtualBox): [`../docs/`](../docs/) at repo root.

## Example: web server VM

```bash
git clone https://github.com/duskdem0n83/NCAE.git
cd NCAE/web-server
cat README.md
# follow bootstrap.sh on Ubuntu
```

## Network (default lab plan)

| Host | Interface | IP (example) |
|------|-----------|----------------|
| MikroTik CHR | `ether2` (LAN) | `192.168.88.1/24` |
| Web (Ubuntu) | `enp0s8` | `192.168.88.10/24` |
| DNS (Rocky) | `enp0s8` | `192.168.88.20/24` |
| Mail (Rocky) | `enp0s8` | `192.168.88.30/24` |
| Database (Rocky) | `enp0s8` | `192.168.88.40/24` |

Use VirtualBox **Internal Network** `intnet-ncae` on all guests. Details: [`../docs/lab-topology.md`](../docs/lab-topology.md).
