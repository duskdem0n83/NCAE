from __future__ import annotations

import os
from pathlib import Path


def default_scenarios_dir() -> Path:
    env = os.environ.get("NCAE_TRAINER_SCENARIOS_DIR")
    if env:
        return Path(env).expanduser().resolve()
    cwd = Path.cwd() / "scenarios"
    if cwd.is_dir():
        return cwd.resolve()
    # Installed from NCAE/trainer/ (scenarios next to pyproject.toml)
    here = Path(__file__).resolve().parent
    trainer_scenarios = here.parent.parent / "scenarios"
    if trainer_scenarios.is_dir():
        return trainer_scenarios.resolve()
    return cwd.resolve()


def unsafe_paths_allowed() -> bool:
    return os.environ.get("NCAE_TRAINER_UNSAFE_PATHS") == "1"
