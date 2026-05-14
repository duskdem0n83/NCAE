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
    # Repo-style layout: repo_root/scenarios when cwd is repo root
    here = Path(__file__).resolve().parent
    repo_scenarios = here.parent.parent.parent / "scenarios"
    if repo_scenarios.is_dir():
        return repo_scenarios.resolve()
    return cwd.resolve()


def unsafe_paths_allowed() -> bool:
    return os.environ.get("NCAE_TRAINER_UNSAFE_PATHS") == "1"
