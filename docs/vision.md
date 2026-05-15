# Vision: NCAE-style lab trainer (VirtualBox / shell)

## Elevator pitch

This project is an **offline-first, shell-driven training program** that runs inside a **Linux guest on Oracle VirtualBox**. It delivers **repeatable, scored practice scenarios** that mirror NCAE pressure: bring services up, keep them healthy, harden configurations, respond to scripted internal and external threats, and recover quickly when something fails. The goal is **proficiency through deliberate practice**, not a clone of official scoring infrastructure.

## Personas

### Student competitor

Practices alone or with a team; wants **short sessions** with clear feedback, hints that do not replace thinking, and a sense of progression from “single service” to “small estate with interference.”

### Team captain / coach

Wants **assignable scenarios**, reproducible VMs, and **simple reports** (pass/fail, time-to-recover, checklist coverage) to run a practice schedule without maintaining bespoke scripts per exercise.

### Solo practicer

Runs the trainer on a **disposable VM snapshot**; values **idempotent setup**, safe defaults, and the ability to reset to a known baseline in minutes.

## Learning objectives (observable)

- Restore a documented service to **healthy** (process + socket + functional probe, not only `ss -lntp`) within a time box after a random failure inject.
- Apply a **minimal hardening delta** (permissions, firewall rule, service hardening flag) and prove it with checks the tool validates.
- Detect a scripted **internal threat** (unexpected user, cron, modified binary checksum of a watched file in lab scope) and remediate with evidence in a short written log (stdout template acceptable for v1).
- Detect a scripted **external-style threat** (local-only brute force or exploit against a intentionally weak lab service) and break the kill chain without “cheating” by deleting the scenario engine.
- Complete a **handoff drill**: export status (services, ports, last errors) in a structured format suitable for a teammate.

## User journeys

### First run (install → first scenario)

1. Import or build a Linux VM in VirtualBox; clone a **golden snapshot** named `trainer-clean`.
2. Install trainer package (pip or distro package — implementation detail in engineering spec).
3. Run `trainer init` (or equivalent) to verify sudo, required tools, and writable state directory.
4. Run `trainer start tutorial-01`; complete guided checks; receive score and debrief.

### Weekly practice

1. Restore `trainer-clean` snapshot.
2. Run `trainer start <scenario-id> --seed <n>` for reproducibility.
3. Review debrief; captain assigns next scenario from backlog themes.

### Recovery from a bad session

1. Restore snapshot **or** run `trainer reset` to rebuild lab state from manifests (preferred long-term; snapshot acceptable for v1).

## Scenario taxonomy

| Category        | Example injects (lab-safe)                                      | Success signal                          |
|----------------|------------------------------------------------------------------|-----------------------------------------|
| Availability   | Stop unit, bind wrong port, saturate with local fork bomb cap  | SLA probe passes N times consecutively |
| Integrity      | Swap config with known-bad file in watched directory            | Checksum + service behavior restored    |
| Confidentiality| Leaked “flag” file in world-readable path (fake secret)         | Permissions fixed + file removed/moved |
| Recovery       | Delete logs or corrupt DB in lab SQLite                         | Restore from provided backup artifact   |
| Hardening      | Open firewall; enable weak cipher suite in lab nginx            | CIS-like check script passes            |

## Simulation model

- **Manifest-first:** Each scenario declares **starting topology** (packages, units, files), **inject schedule** (time-based or event-based), and **validators** (shell or small Python probes).
- **Truth vs story:** The engine knows ground truth; the student only sees what a real admin would (logs, `systemctl`, `curl`, etc.). No hidden “answer key” in v1 UI beyond optional `--hint` levels.
- **Difficulty ramp:** Tutorial → single service → multi-service → concurrent injects → time pressure and partial observability (e.g., noisy decoy logs in later versions).

## MVP scope

**In scope for MVP**

- CLI runner on Linux guests; **two reference distros**: **Ubuntu 22.04 LTS** (web server role), **Rocky Linux 8/9** (all other service roles).
- **Scenario pack format** (YAML or TOML) with validators as executable checks returning structured JSON to stdout.
- **Three bundled scenarios:** tutorial (no adversary), availability drill, simple hardening drill.
- **Local scoring:** time, pass/fail per check, written debrief to `stdout` and optional JSON file.
- **Safety rails:** refuse to run as root except where documented; block paths outside lab prefixes unless `--i-know-what-im-doing`.

**Later**

- Full “red team” narrative, Windows guests, networked multi-VM labs, web dashboard, authenticated hint marketplace.

## Risks and mitigations

| Risk                         | Mitigation                                                      |
|-----------------------------|------------------------------------------------------------------|
| Student breaks host VM      | Snapshot workflow + `reset`; never touch `/` outside allowlist |
| Scenarios become stale      | Versioned packs; CI runs validators on reference VM image        |
| False sense of security     | Docs state unofficial trainer; map skills to real event rubric   |
| Maintenance burden          | Small scenario API; shared library checks; minimal dependencies    |

## Success metrics (v1)

- A new user completes **tutorial-01** in under **30 minutes** on reference hardware without hand-editing scenario sources.
- **90%+** of bundled checks pass on a clean reference VM after `trainer doctor` reports green.
- Captain can run **three different seeds** of the same scenario and see **deterministic** inject ordering for a fixed seed (documented property).

## Assumptions

- **Web server** guest: **Ubuntu 22.04 LTS** x86_64 (`apt`, `systemctl`, typical nginx/Apache paths).
- **Other services** guest: **Rocky Linux** 8 or 9 x86_64 (`dnf`, `systemctl`, often **SELinux enforcing**).
- Network is **host-only** or internal lab networking between guests; scenarios do not require inbound internet from the public internet.
- Student has basic Linux shell literacy (cd, editors, systemctl).
