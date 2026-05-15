# Lab topology (NCAE-style)

GitHub monorepo: **https://github.com/duskdemon83/NCAE** â€” one subfolder per VM under [`NCAE/`](../NCAE/README.md).

## VMs

| VM name | Subfolder | OS | Example IP |
|---------|-----------|-----|------------|
| `ncae-router` | `NCAE/mikrotik-router/` | MikroTik CHR | `192.168.88.1` |
| `ncae-web` | `NCAE/web-server/` | Ubuntu 22.04 | `192.168.88.10` |
| `ncae-dns` | `NCAE/dns/` | Rocky 9 | `192.168.88.20` |
| `ncae-mail` | `NCAE/mail/` | Rocky 9 | `192.168.88.30` |
| `ncae-db` | `NCAE/database/` | Rocky 9 | `192.168.88.40` |

Optional: install [`NCAE/trainer/`](../NCAE/trainer/) on any Linux guest for scenario checks.

## VirtualBox networking

1. Create internal network name: **`intnet-ncae`** (VirtualBox does not require pre-creating it; set the name on each NIC).
2. **Router:** Adapter 1 = NAT (optional), Adapter 2 = Internal `intnet-ncae`.
3. **All Linux VMs:** Adapter 1 = Internal `intnet-ncae` (or Adapter 2 if Adapter 1 is NAT for updates only).
4. Default gateway on Linux guests: **`192.168.88.1`**.

## Clone on each VM

```bash
git clone https://github.com/duskdemon83/NCAE.git
cd NCAE/<service-folder>
```

Example (DNS):

```bash
cd NCAE/dns && ./bootstrap.sh
```

## Guides

- Router: [`virtualbox-mikrotik.md`](virtualbox-mikrotik.md)
- Web: [`virtualbox-ubuntu.md`](virtualbox-ubuntu.md)
- Rocky services: [`virtualbox-rocky.md`](virtualbox-rocky.md)

## Windows host

Run the trainer from `NCAE/trainer/` for smoke tests without VMs.
