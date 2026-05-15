from __future__ import annotations

import os
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

from ncae_trainer.config import unsafe_paths_allowed
from ncae_trainer.schema import ScenarioSpec, load_scenario, scenario_yaml_path


@dataclass
class ValidatorResult:
    validator_id: str
    description: str
    command: list[str]
    returncode: int
    stdout: str
    stderr: str


def discover_scenario_dirs(scenarios_root: Path) -> list[Path]:
    if not scenarios_root.is_dir():
        return []
    out: list[Path] = []
    for child in sorted(scenarios_root.iterdir()):
        if child.is_dir() and scenario_yaml_path(child).is_file():
            out.append(child)
    return out


def resolve_pack_dir(scenarios_root: Path, scenario_id: str) -> Path:
    target = (scenarios_root / scenario_id).resolve()
    root = scenarios_root.resolve()
    if not unsafe_paths_allowed():
        try:
            target.relative_to(root)
        except ValueError as exc:
            raise ValueError("scenario path escapes scenarios directory") from exc
    if not target.is_dir():
        raise FileNotFoundError(f"scenario pack not found: {scenario_id}")
    if not scenario_yaml_path(target).is_file():
        raise FileNotFoundError(f"missing scenario.yaml in {target}")
    return target


def _validator_command(pack_dir: Path, run: str) -> list[str]:
    script = (pack_dir / run).resolve()
    if not unsafe_paths_allowed():
        try:
            script.relative_to(pack_dir.resolve())
        except ValueError as exc:
            raise ValueError("validator script escapes pack directory") from exc
    if not script.is_file():
        raise FileNotFoundError(f"validator script missing: {script}")
    suffix = script.suffix.lower()
    if suffix == ".py":
        return [sys.executable, str(script)]
    if suffix == ".sh":
        shell = os.environ.get("NCAE_TRAINER_SHELL", "bash")
        return [shell, str(script)]
    raise ValueError(f"unsupported validator type for {script}")


def run_validators(pack_dir: Path, spec: ScenarioSpec) -> list[ValidatorResult]:
    results: list[ValidatorResult] = []
    env = os.environ.copy()
    env["NCAE_TRAINER_PACK_DIR"] = str(pack_dir.resolve())
    for v in spec.validators:
        cmd = _validator_command(pack_dir, v.run)
        proc = subprocess.run(
            cmd,
            cwd=str(pack_dir.resolve()),
            capture_output=True,
            text=True,
            env=env,
            timeout=120,
        )
        results.append(
            ValidatorResult(
                validator_id=v.id,
                description=v.description,
                command=cmd,
                returncode=proc.returncode,
                stdout=proc.stdout,
                stderr=proc.stderr,
            )
        )
    return results


def load_and_run(scenarios_root: Path, scenario_id: str) -> tuple[ScenarioSpec, list[ValidatorResult]]:
    pack = resolve_pack_dir(scenarios_root, scenario_id)
    spec = load_scenario(scenario_yaml_path(pack))
    if spec.scenario_id != scenario_id:
        raise ValueError(f"scenario id mismatch: folder {scenario_id!r} vs yaml id {spec.scenario_id!r}")
    if spec.inject_mode not in ("none",):
        raise ValueError(f"inject mode {spec.inject_mode!r} not supported in this version")
    results = run_validators(pack, spec)
    return spec, results
