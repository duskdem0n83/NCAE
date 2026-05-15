# NCAE lab (GitHub: duskdemon83/NCAE)

If **`https://github.com/duskdemon83/NCAE`** is empty or 404, create the **empty** repo on GitHub first â€” see **[`docs/FIRST-PUSH.md`](docs/FIRST-PUSH.md)**.

VirtualBox lab for NCAE-style practice: **MikroTik router**, **Ubuntu web server**, **Rocky Linux** per service (DNS, mail, database), plus a **Python trainer** CLI.

## Repository layout

```
NCAE/
  mikrotik-router/   # CHR router (config notes + network-plan.rsc)
  web-server/        # Ubuntu
  dns/               # Rocky
  mail/              # Rocky
  database/          # Rocky
  trainer/           # ncae-trainer Python package
docs/                # VirtualBox guides
```

**Clone (any VM):**

```bash
git clone https://github.com/duskdemon83/NCAE.git
cd NCAE
```

Service-specific steps: [`NCAE/README.md`](NCAE/README.md)

## Windows (trainer smoke test)

```powershell
cd NCAE\trainer
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -e .
python -m ncae_trainer doctor
python -m ncae_trainer run tutorial-01
```

## Documentation

| Topic | Doc |
|-------|-----|
| Full topology + IPs | [`docs/lab-topology.md`](docs/lab-topology.md) |
| MikroTik CHR | [`docs/virtualbox-mikrotik.md`](docs/virtualbox-mikrotik.md) |
| Ubuntu web VM | [`docs/virtualbox-ubuntu.md`](docs/virtualbox-ubuntu.md) |
| Rocky service VMs | [`docs/virtualbox-rocky.md`](docs/virtualbox-rocky.md) |
| First push / empty GitHub | [`docs/FIRST-PUSH.md`](docs/FIRST-PUSH.md) |
| Push / GitHub issues | [`docs/github-setup.md`](docs/github-setup.md) |
