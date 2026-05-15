from __future__ import annotations

import sys
from dataclasses import dataclass
from pathlib import Path

import yaml

KNOWN_SCHEMA_VERSIONS = frozenset({"1"})


@dataclass
class ValidatorSpec:
    id: str
    description: str
    run: str


@dataclass
class ScenarioSpec:
    scenario_id: str
    title: str
    description: str
    inject_mode: str
    validators: list[ValidatorSpec]
    schema_version: str


def _normalize_schema_version(raw: object) -> str:
    if raw is None:
        return "1"
    if isinstance(raw, bool):
        raise ValueError("schema_version must not be a boolean")
    if isinstance(raw, int):
        return str(raw)
    if isinstance(raw, str):
        s = raw.strip()
        return s if s else "1"
    raise ValueError("schema_version must be a string or integer")


def _warn_unknown_schema_version(scenario_id: str, version: str) -> None:
    if version in KNOWN_SCHEMA_VERSIONS:
        return
    known = ", ".join(sorted(KNOWN_SCHEMA_VERSIONS))
    print(
        f"WARN: scenario {scenario_id!r}: unsupported schema_version {version!r} (known: {known})",
        file=sys.stderr,
    )


def load_scenario(path: Path) -> ScenarioSpec:
    raw = yaml.safe_load(path.read_text(encoding="utf-8"))
    if not isinstance(raw, dict):
        raise ValueError("scenario root must be a mapping")
    sid = raw.get("id")
    if not isinstance(sid, str) or not sid.strip():
        raise ValueError("missing or invalid string field: id")
    sid = sid.strip()
    schema_version = _normalize_schema_version(raw.get("schema_version"))
    _warn_unknown_schema_version(sid, schema_version)
    title = raw.get("title")
    if not isinstance(title, str):
        title = sid
    desc = raw.get("description")
    if not isinstance(desc, str):
        desc = ""
    inject = raw.get("inject") or {}
    if not isinstance(inject, dict):
        raise ValueError("inject must be a mapping")
    mode = inject.get("mode", "none")
    if not isinstance(mode, str):
        raise ValueError("inject.mode must be a string")
    vals_raw = raw.get("validators")
    if not isinstance(vals_raw, list) or not vals_raw:
        raise ValueError("validators must be a non-empty list")
    validators: list[ValidatorSpec] = []
    for i, item in enumerate(vals_raw):
        if not isinstance(item, dict):
            raise ValueError(f"validators[{i}] must be a mapping")
        vid = item.get("id")
        if not isinstance(vid, str) or not vid.strip():
            raise ValueError(f"validators[{i}].id invalid")
        vdesc = item.get("description")
        if not isinstance(vdesc, str):
            vdesc = ""
        run = item.get("run")
        if not isinstance(run, str) or not run.strip():
            raise ValueError(f"validators[{i}].run invalid")
        validators.append(ValidatorSpec(id=vid, description=vdesc, run=run.strip()))
    return ScenarioSpec(
        scenario_id=sid,
        title=title,
        description=desc,
        inject_mode=mode,
        validators=validators,
        schema_version=schema_version,
    )


def scenario_yaml_path(pack_dir: Path) -> Path:
    return pack_dir / "scenario.yaml"
