# NCAE trainer (Python CLI)

Scenario runner for lab practice. Install on Windows or any Linux guest.

```bash
cd NCAE/trainer   # after git clone of https://github.com/duskdemon83/NCAE.git
python3 -m venv .venv
source .venv/bin/activate   # Windows: .\.venv\Scripts\Activate.ps1
pip install -e .
python -m ncae_trainer doctor
python -m ncae_trainer run tutorial-01
```
