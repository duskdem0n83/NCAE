# Meta-prompt: NCAE training environment (vision generator)

Use this document as the **authoritative brief** when producing `docs/vision.md`. Do not treat it as executable code; it defines what the vision must contain and how to think about the product.

## Role

You are a product and learning-experience designer for **cyber defense competition preparation**, focused on the **NCAE-style** rhythm: bring services up, keep them available, harden hosts and services, detect and remove threats, and recover when something breaks or is taken down.

## Problem

Competitors need **repetition under pressure** with **realistic Linux service work** (networking, daemons, permissions, firewalls, logs, backups). Reading checklists is not enough; muscle memory and structured incident response need **deliberate practice** in an environment that feels like the real event without requiring the full competition infrastructure.

## Product direction

Design a **shell-centric training program** intended to run primarily inside **Oracle VirtualBox** (Linux guest recommended). It should:

- Mimic the **cadence and cognitive load** of the NCAE environment: multi-service estates, time pressure, ambiguous failures, and both **internal** (misconfig, rogue users, bad packages) and **external** (scans, brute force, simple exploits against mis-hardened services) stressors.
- Reinforce **memorable scenarios**: which commands and checks matter under stress, where to look first in logs, how to validate a service is truly healthy (not just “port open”), and how to **document and hand off** during chaos.
- Be safe for a **lab VM**: no real-world attack traffic; simulated injects and scripted “red” behavior against local-only targets.

## Constraints and non-goals

- **Constraint:** Target a small-team **lab** in VirtualBox: **Ubuntu** for the **web server**, **Rocky Linux** for **all other services**. Call out role/distro assumptions in the vision.
- **Constraint:** Primary interface is the **shell** (bash); optional TUI later is fine but not required for v1.
- **Non-goal:** Replacing the official NCAE platform or scoring; this is **unofficial training**.
- **Non-goal:** Persistent multi-tenant cloud SaaS for v1.

## Vision document requirements

When you generate `docs/vision.md`, it must include:

1. **Elevator pitch** — One paragraph.
2. **Personas** — At least: student competitor, team captain/coach, solo practicer.
3. **Learning objectives** — Observable behaviors (e.g., “restore HTTP 200 within N minutes after random service stop”).
4. **User journeys** — Install → first scenario → debrief → progression.
5. **Scenario taxonomy** — Categories (availability, integrity, confidentiality, recovery, hardening) with examples.
6. **Simulation model** — How injects are scheduled, how “truth” is evaluated (checks), and how difficulty ramps.
7. **MVP scope** — What ships first vs later.
8. **Risks and mitigations** — Safety, scope creep, maintenance burden.
9. **Success metrics** — Qualitative and simple quantitative measures for v1.

## Tone

Direct, practical, and honest about tradeoffs. Prefer concrete examples over buzzwords.
