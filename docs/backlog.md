# Product backlog: epics, sprints, and issues

This backlog tracks the trainer described in `docs/vision.md` and `docs/engineering-spec.md`. IDs are stable for import into a tracker (GitHub Issues, Linear, etc.).

## Epics

| Epic ID | Title                         | Goal                                                      |
|---------|-------------------------------|-----------------------------------------------------------|
| E-01    | Scenario runtime MVP          | Load YAML packs, run validators, report results          |
| E-02    | Inject scheduler              | Time- and event-based injects with safe execution model   |
| E-03    | Scenario pack library         | Bundled scenarios across taxonomy from vision doc       |
| E-04    | Safety, reset, and snapshots  | Path sandbox, `reset`, documentation for VM snapshots     |
| E-05    | Coach / team reporting        | JSON reports, seeds, reproducible runs                    |

## Sprints

| Sprint   | Dates (placeholder) | Theme                          | Epics        |
|----------|---------------------|--------------------------------|--------------|
| Sprint 1 | Week 1              | Foundation + smoke scenario    | E-01 (slice) |
| Sprint 2 | Week 2              | Doctor + list + schema hardening | E-01, E-04 |
| Sprint 3 | Week 3              | First timeline inject          | E-02         |
| Sprint 4 | Week 4              | Availability + hardening packs | E-03         |
| Sprint 5 | Week 5              | Reporting + seeds              | E-05         |

## Issues (all)

### Sprint 1

| Issue ID   | Title                                    | Epic | Type   | Acceptance criteria |
|------------|------------------------------------------|------|--------|---------------------|
| S1-I-001   | Add Python package scaffold + README     | E-01 | Story  | `pip install -e .` installs `trainer` console script |
| S1-I-002   | Parse `scenario.yaml` minimal schema     | E-01 | Story  | Invalid YAML fails with exit 2 and clear message |
| S1-I-003   | Implement `trainer list`                 | E-01 | Story  | Lists `tutorial-01` from bundled scenarios dir |
| S1-I-004   | Implement `trainer run tutorial-01`    | E-01 | Story  | Runs validators; prints PASS/FAIL summary |
| S1-I-005   | Bundle `tutorial-01` with noop check     | E-01 | Story  | Shell check exits 0; documented in README |

### Sprint 2

| Issue ID   | Title                                    | Epic | Type   | Acceptance criteria |
|------------|------------------------------------------|------|--------|---------------------|
| S2-I-001   | `trainer doctor` command                 | E-01 | Story  | Checks Python, PyYAML, scenarios path |
| S2-I-002   | Scenario path sandbox                   | E-04 | Story  | Rejects traversal paths by default |
| S2-I-003   | Schema version field + validation      | E-01 | Task   | Warn on unknown `schema_version` |
| S2-I-004   | Document VM snapshot workflow          | E-04 | Docs   | Linked from README |

### Sprint 3

| Issue ID   | Title                                    | Epic | Type   | Acceptance criteria |
|------------|------------------------------------------|------|--------|---------------------|
| S3-I-001   | Timeline inject MVP                     | E-02 | Story  | One delayed shell inject before validators |
| S3-I-002   | Inject audit log to state dir           | E-02 | Task   | Append-only JSON lines |

### Sprint 4

| Issue ID   | Title                                    | Epic | Type   | Acceptance criteria |
|------------|------------------------------------------|------|--------|---------------------|
| S4-I-001   | Scenario: availability drill            | E-03 | Story  | systemd unit stop inject + recovery checks |
| S4-I-002   | Scenario: simple hardening drill        | E-03 | Story  | Permission/firewall delta with checks |

### Sprint 5

| Issue ID   | Title                                    | Epic | Type   | Acceptance criteria |
|------------|------------------------------------------|------|--------|---------------------|
| S5-I-001   | `--report-json` stable schema            | E-05 | Story  | Documented JSON v1 |
| S5-I-002   | `--seed` for RNG / inject order          | E-05 | Story  | Same seed â†’ same order in golden test |

## GitHub import (labels, milestones, issues)

1. Create an **empty** repository on GitHub (for example `ncae-trainer`) under your user or org.
2. Push this projectâ€™s `main` branch to that repository.
3. Create a **fine-grained PAT** (or classic token) with permission to create **issues** and **milestones** on that repo (`Contents: Read` is enough alongside **Issues: Write** for the API calls used).
4. In PowerShell from the repo root:

   ```powershell
   $env:GITHUB_TOKEN = "<your-token>"
   .\NCAE\trainer\scripts\import-github-issues.ps1 -Owner "duskdemon83" -Repo "NCAE"
   ```

   Optional dry run (no HTTP mutations inside `Invoke-GH`; labels/milestones still print as DRY):

   ```powershell
   .\scripts\import-github-issues.ps1 -Owner "you" -Repo "ncae-trainer" -DryRun
   ```

   With `-DryRun`, no GitHub token is required.

The script creates **labels** (`epic:E-01` â€¦ `epic:E-05`, `sprint:1` â€¦ `sprint:5`, `type:story|task|docs`), **milestones** `Sprint 1` â€¦ `Sprint 5`, then **issues** with titles like `S1-I-003: Implement trainer list`. Re-running the script **skips** issues whose titles already exist.

### GitHub CLI alternative

If you install the [GitHub CLI](https://cli.github.com/) (`gh`), you can create issues manually with the same title pattern and labels; the PowerShell script remains the fastest bulk path on Windows without `gh`.
