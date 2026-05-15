# Software engineering specification

**Product:** NCAE-style lab trainer (see `docs/vision.md`)  
**Reference guests:** Ubuntu 22.04 LTS (web server), Rocky Linux 8/9 (other services); systemd, x86_64  
**Primary interface:** POSIX shell + Python CLI

## 1. Goals and scope

Deliver a **maintainable MVP** that can load scenario packs, run injects on a schedule, execute validators, and emit a **scored debrief**. Out of scope for MVP: multi-VM orchestration, web UI, Windows guests.

## 2. System context

```mermaid
flowchart LR
  subgraph vbox [VirtualBox Linux guest]
    CLI[trainer CLI]
    ENG[Scenario engine]
    SCN[Scenario pack files]
    STATE[(State dir)]
    CLI --> ENG
    ENG --> SCN
    ENG --> STATE
  end
  Student[Student shell] --> CLI
```

- **Inputs:** scenario pack on disk, CLI flags, environment variables (prefix `NCAE_TRAINER_`).
- **Outputs:** human-readable report on stdout, optional `--report-json PATH`.

## 3. Technology choices

| Area            | Choice                                      | Rationale                                      |
|-----------------|---------------------------------------------|------------------------------------------------|
| Language        | Python **3.11+**                            | Readable, good stdlib, easy checks in Python   |
| Packaging       | `pyproject.toml` (hatchling or setuptools)  | Standard install via `pip install -e .`        |
| Scenario format | **YAML** 1.2 (`PyYAML` dependency)          | Human-editable; widely known                    |
| CLI             | `argparse` (stdlib)                         | Zero extra CLI deps for MVP                    |
| Concurrency     | Sequential inject scheduler in MVP          | Simpler to reason about under sudo edge cases  |

## 4. Repository layout (target)

```
docs/
  prompts.md
  vision.md
  engineering-spec.md
  backlog.md
src/
  ncae_trainer/
    __init__.py
    __main__.py
    cli.py
    config.py
    engine.py
    schema.py
scenarios/
  tutorial-01/
    scenario.yaml
pyproject.toml
README.md
```

## 5. Scenario pack schema (MVP)

File: `scenario.yaml` at pack root.

```yaml
id: tutorial-01
title: Tutorial — engine smoke test
description: >
  Short description for humans.
requires:
  role: web              # web | services (informational for now)
  distro: ubuntu-22.04 # or rocky-9 for non-web packs; engine may warn only
  commands: [systemctl] # optional; doctor checks PATH
inject:
  mode: none              # none | timeline (MVP: none or simple timeline)
validators:
  - id: check-ok
    description: Placeholder check always passes in sprint 1
    run: checks/ok.sh
```

**Validator contract:** executable referenced by `run` is invoked with working directory = scenario pack root. Exit code `0` = pass, non-zero = fail. Stderr may contain hints for debrief.

**Future:** timeline entries with `at_seconds`, `action` (script path), `as_user`.

## 6. CLI surface (MVP)

| Command            | Purpose                                                |
|--------------------|--------------------------------------------------------|
| `trainer doctor`   | Verify Python version, YAML import, scenarios dir      |
| `trainer list`     | Print discovered scenario ids                          |
| `trainer run ID`   | Load pack, run validators once, print pass/fail      |

Aliases acceptable (`start` → `run`) if documented.

Flags (MVP subset):

- `--scenarios-dir PATH` (default: `./scenarios` next to CWD or package-relative — **spec:** default `scenarios/` under repo root when developing; installed wheel bundles `scenarios/` via package data later).

## 7. Security and safety

- Engine refuses scenario paths **outside** scenarios directory unless `NCAE_TRAINER_UNSAFE_PATHS=1`.
- Validators run as **current user**; scenarios requiring root must document `sudo` usage and be gated behind explicit scenario tag `requires_root: true` (post-MVP) — **Sprint 1:** no sudo injects.
- No network calls from engine in MVP.

## 8. Error handling and logging

- Structured messages to stderr with `ERROR|WARN|INFO` prefixes.
- Exit codes: `0` success, `1` validation failure, `2` usage/config error, `3` internal error.

## 9. Testing strategy

- **Unit tests:** `pytest` for schema parsing and engine wiring (add when schema grows).
- **Smoke:** CI or local `trainer doctor` + `trainer run tutorial-01`.

## 10. Versioning and compatibility

- Semantic versioning for the **trainer** package; scenario packs declare `schema_version: 1` inside YAML (Sprint 1 optional field).

## 11. Open decisions

- Whether to embed scenarios in wheel or ship as separate tarball (defer to post-MVP).
- Timeline inject executor vs external `cron` helper scripts (defer complexity).
