#!/usr/bin/env python3
"""Validate dialogue JSON files for the OneWordVillage project."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


REQUIRED_DIALOGUE_KEYS = ("id", "npc_id", "turns")
REQUIRED_TURN_KEYS = ("player_line_id", "player_text", "npc_text", "effects")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Validate dialogue JSON files.")
    parser.add_argument(
        "paths",
        nargs="*",
        default=["data/dialogues"],
        help="Directories or files to validate (default: data/dialogues).",
    )
    return parser.parse_args()


def collect_json_files(paths: list[str]) -> list[Path]:
    files: list[Path] = []
    for raw_path in paths:
        path = Path(raw_path)
        if path.is_file():
            if path.suffix.lower() == ".json":
                files.append(path)
            continue
        if path.is_dir():
            files.extend(sorted(path.rglob("*.json")))
    return files


def is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def validate_dialogue(path: Path) -> list[str]:
    errors: list[str] = []

    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return [f"{path}: invalid JSON ({exc.msg})"]
    except OSError as exc:
        return [f"{path}: file read error ({exc})"]

    if not isinstance(payload, dict):
        return [f"{path}: root must be object"]

    for key in REQUIRED_DIALOGUE_KEYS:
        if key not in payload:
            errors.append(f"{path}: missing required key '{key}'")

    if errors:
        return errors

    if not isinstance(payload["id"], str) or not payload["id"].strip():
        errors.append(f"{path}: 'id' must be non-empty string")
    if not isinstance(payload["npc_id"], str) or not payload["npc_id"].strip():
        errors.append(f"{path}: 'npc_id' must be non-empty string")

    turns = payload["turns"]
    if not isinstance(turns, list) or len(turns) == 0:
        errors.append(f"{path}: 'turns' must be non-empty array")
        return errors

    for index, turn in enumerate(turns):
        prefix = f"{path}: turns[{index}]"
        if not isinstance(turn, dict):
            errors.append(f"{prefix} must be object")
            continue

        for key in REQUIRED_TURN_KEYS:
            if key not in turn:
                errors.append(f"{prefix} missing required key '{key}'")
        if errors:
            continue

        if not isinstance(turn["player_line_id"], str) or not turn["player_line_id"].strip():
            errors.append(f"{prefix}.player_line_id must be non-empty string")
        if not isinstance(turn["player_text"], str):
            errors.append(f"{prefix}.player_text must be string")
        if not isinstance(turn["npc_text"], str):
            errors.append(f"{prefix}.npc_text must be string")
        if "audio" in turn and not isinstance(turn["audio"], str):
            errors.append(f"{prefix}.audio must be string when present")

        effects = turn["effects"]
        if not isinstance(effects, dict):
            errors.append(f"{prefix}.effects must be object")
            continue

        for effect_key, effect_value in effects.items():
            if not isinstance(effect_key, str) or not effect_key.strip():
                errors.append(f"{prefix}.effects has invalid key")
            if not is_int(effect_value):
                errors.append(f"{prefix}.effects['{effect_key}'] must be integer")

    return errors


def main() -> int:
    args = parse_args()
    files = collect_json_files(args.paths)
    if not files:
        print("No dialogue JSON files found to validate.", file=sys.stderr)
        return 1

    all_errors: list[str] = []
    for json_file in files:
        all_errors.extend(validate_dialogue(json_file))

    if all_errors:
        for error in all_errors:
            print(error, file=sys.stderr)
        return 1

    print(f"Dialogue validation passed ({len(files)} files).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
