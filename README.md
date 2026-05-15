# NCAE lab trainer

Unofficial practice tool for **NCAE-style** Linux service work: scenarios, checks, and debriefs meant to run in a **VirtualBox Linux guest** (Ubuntu 22.04 LTS is the reference).

Documentation:

- `docs/prompts.md` — meta-prompt used to shape the vision
- `docs/vision.md` — product vision
- `docs/engineering-spec.md` — technical specification
- `docs/backlog.md` — epics, sprints, and issues
- `docs/virtualbox-ubuntu.md` — **Ubuntu VM in VirtualBox** (step-by-step)
- `docs/github-setup.md` — **GitHub repo, push, PAT, issue import**

## Install (development)

```bash
cd /path/to/this/repo
python3.11 -m venv .venv
source .venv/bin/activate
pip install -e .
```

## Commands

```bash
trainer doctor
trainer list
trainer run tutorial-01
```

Use `--scenarios-dir PATH` if your scenario packs live somewhere other than the default (`scenarios/` next to the current working directory, or next to the repo when developing).

## VirtualBox (Ubuntu lab VM)

Step-by-step (install Ubuntu, Guest Additions, `git clone`, venv, run trainer, snapshots): **`docs/virtualbox-ubuntu.md`**.

Summary:

1. Build an Ubuntu VM in VirtualBox, install this repo **inside the guest**, run `python -m ncae_trainer doctor` and `python -m ncae_trainer run tutorial-01`.
2. Take snapshot **`trainer-clean`** when everything is green; restore it when you want a reset.

## Safety

Scenario execution stays under the resolved scenarios directory unless `NCAE_TRAINER_UNSAFE_PATHS=1` is set (not recommended).

## GitHub

First-time push, HTTPS token, and bulk issue import: **`docs/github-setup.md`**.

CI runs on push/PR via `.github/workflows/ci.yml` (Ubuntu smoke: install, `doctor`, `run tutorial-01`).

To bulk-create **labels, milestones, and issues** from `docs/backlog.md`, use `scripts/import-github-issues.ps1` (see the “GitHub import” section in `docs/backlog.md`).
