from __future__ import annotations

import argparse
import sys
from pathlib import Path

import yaml

from ncae_trainer import __version__
from ncae_trainer.config import default_scenarios_dir
from ncae_trainer.engine import discover_scenario_dirs, load_and_run
from ncae_trainer.schema import load_scenario, scenario_yaml_path


def _err(msg: str) -> None:
    print(f"ERROR: {msg}", file=sys.stderr)


def cmd_doctor(scenarios_dir: Path) -> int:
    print(f"trainer {__version__}")
    print(f"Python: {sys.version.split()[0]}")
    try:
        yaml.safe_load("a: 1")
    except Exception as exc:  # noqa: BLE001
        _err(f"PyYAML broken: {exc}")
        return 3
    print("PyYAML: OK")
    print(f"Scenarios dir: {scenarios_dir}")
    if not scenarios_dir.is_dir():
        _err("scenarios directory does not exist")
        return 2
    packs = discover_scenario_dirs(scenarios_dir)
    print(f"Scenario packs found: {len(packs)}")
    return 0


def cmd_list(scenarios_dir: Path) -> int:
    if not scenarios_dir.is_dir():
        _err(f"scenarios directory not found: {scenarios_dir}")
        return 2
    packs = discover_scenario_dirs(scenarios_dir)
    if not packs:
        print("(no scenarios)")
        return 0
    for p in packs:
        try:
            spec = load_scenario(scenario_yaml_path(p))
            print(f"{spec.scenario_id}\t{spec.title}")
        except Exception as exc:  # noqa: BLE001
            print(f"{p.name}\t(broken: {exc})")
    return 0


def cmd_run(scenarios_dir: Path, scenario_id: str) -> int:
    try:
        spec, results = load_and_run(scenarios_dir, scenario_id)
    except FileNotFoundError as exc:
        _err(str(exc))
        return 2
    except ValueError as exc:
        _err(str(exc))
        return 2
    except OSError as exc:
        _err(str(exc))
        return 3

    print(f"Scenario: {spec.scenario_id} — {spec.title}")
    if spec.description.strip():
        print(spec.description.strip())
    print()
    failed = False
    for r in results:
        status = "PASS" if r.returncode == 0 else "FAIL"
        if r.returncode != 0:
            failed = True
        print(f"[{status}] {r.validator_id}")
        if r.description.strip():
            print(f"        {r.description.strip()}")
        if r.stderr.strip():
            print(r.stderr.rstrip())
        if r.returncode != 0 and r.stdout.strip():
            print(r.stdout.rstrip())
    print()
    if failed:
        print("Summary: FAIL")
        return 1
    print("Summary: PASS")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="trainer")
    parser.add_argument(
        "--scenarios-dir",
        type=Path,
        default=None,
        help="Directory containing scenario pack folders (default: ./scenarios or repo scenarios/)",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_doc = sub.add_parser("doctor", help="Verify environment and list scenario packs")
    p_list = sub.add_parser("list", help="List scenario ids")
    p_run = sub.add_parser("run", help="Run validators for a scenario")
    p_run.add_argument("scenario_id")

    p_start = sub.add_parser("start", help="Alias for run")
    p_start.add_argument("scenario_id")

    args = parser.parse_args(argv)
    scenarios_dir = args.scenarios_dir or default_scenarios_dir()

    if args.command == "doctor":
        return cmd_doctor(scenarios_dir)
    if args.command == "list":
        return cmd_list(scenarios_dir)
    if args.command in ("run", "start"):
        return cmd_run(scenarios_dir, args.scenario_id)
    _err("unknown command")
    return 2
