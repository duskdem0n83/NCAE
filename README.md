# NCAE lab trainer

Unofficial practice tool for **NCAE-style** Linux service work: scenarios, checks, and debriefs meant to run in a **VirtualBox Linux guest** (Ubuntu 22.04 LTS is the reference).

Documentation:

- `docs/prompts.md` — meta-prompt used to shape the vision
- `docs/vision.md` — product vision
- `docs/engineering-spec.md` — technical specification
- `docs/backlog.md` — epics, sprints, and issues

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

## VirtualBox workflow

1. Create a Ubuntu 22.04 VM, install openssh-server, take a snapshot named `trainer-clean`.
2. Clone this repo into the VM, install as above.
3. Run `trainer doctor` then `trainer run tutorial-01`.

## Safety

Scenario execution stays under the resolved scenarios directory unless `NCAE_TRAINER_UNSAFE_PATHS=1` is set (not recommended).

## GitHub

CI runs on push/PR via `.github/workflows/ci.yml` (Ubuntu smoke: install, `doctor`, `run tutorial-01`).

To bulk-create **labels, milestones, and issues** from `docs/backlog.md`, use `scripts/import-github-issues.ps1` (see the “GitHub import” section in `docs/backlog.md`).
