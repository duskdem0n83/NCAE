# Web server VM (Ubuntu)

**VM name:** `ncae-web`  
**OS:** Ubuntu 22.04 LTS  
**Example IP:** `192.168.88.10/24` (gateway `192.168.88.1` on MikroTik)

## Clone on this machine

```bash
git clone https://github.com/duskdemon83/NCAE.git
cd NCAE/web-server
```

## Setup

1. Create the Ubuntu VM: [`../../docs/virtualbox-ubuntu.md`](../../docs/virtualbox-ubuntu.md)
2. Attach NIC to VirtualBox internal network **`intnet-ncae`**
3. Run:

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

4. Optional: install the lab trainer from [`../trainer/`](../trainer/)

```bash
cd ../trainer
python3 -m venv .venv && source .venv/bin/activate
pip install -e .
python -m ncae_trainer doctor
```

5. Snapshot: **`trainer-clean`**
