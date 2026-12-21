#!/usr/bin/env python3

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys


def tracked_paths(root):
    result = subprocess.run(
        ["git", "-C", str(root), "ls-files", "--cached", "-z", "--", "config/fish/conf.d"],
        check=True,
        stdout=subprocess.PIPE,
    )
    return frozenset(os.fsdecode(path) for path in result.stdout.split(b"\0") if path)


def raise_walk_error(error):
    raise error


def discover(root):
    source_dir = root / "config/fish/conf.d"
    if not source_dir.is_dir() or source_dir.is_symlink():
        raise ValueError(f"Fish configuration directory is missing or is a symlink: {source_dir}")
    tracked = tracked_paths(root)
    entries = []
    for directory, subdirectories, filenames in os.walk(source_dir, followlinks=False, onerror=raise_walk_error):
        for name in sorted(subdirectories):
            path = Path(directory) / name
            if path.is_symlink():
                raise ValueError(f"Cannot discover a symlinked directory: {path}")
        for name in sorted(filenames):
            path = Path(directory) / name
            if path.is_symlink() or not path.is_file():
                raise ValueError(f"Cannot discover a symlink or special file: {path}")
            source = path.relative_to(root).as_posix()
            target = ".config/fish/conf.d/" + path.relative_to(source_dir).as_posix()
            entries.append({"source": source, "target": target, "local": source not in tracked})
    return sorted(entries, key=lambda entry: entry["target"])


def check_removals(entries, previous_home_files, allow_removals):
    previous_dir = previous_home_files / ".config/fish/conf.d"
    if previous_dir.is_symlink():
        raise ValueError(f"Cannot inspect a symlinked previous Fish directory: {previous_dir}")
    if not previous_dir.exists():
        return
    current = {entry["target"] for entry in entries}
    previous = set()
    for directory, subdirectories, filenames in os.walk(previous_dir, followlinks=False, onerror=raise_walk_error):
        for name in subdirectories:
            if (Path(directory) / name).is_symlink():
                raise ValueError(f"Cannot inspect a symlinked previous Fish directory: {Path(directory) / name}")
        for name in filenames:
            previous.add((Path(directory) / name).relative_to(previous_home_files).as_posix())
    removed = sorted(previous - current)
    if removed and not allow_removals:
        raise ValueError("Previously managed Fish files are missing: " + ", ".join(removed))
    if removed:
        print("Allowing removal of previously managed Fish files: " + ", ".join(removed), file=sys.stderr)


def check_targets(entries, home):
    for entry in entries:
        target = home / entry["target"]
        if not os.path.lexists(target):
            continue
        if target.is_symlink() and re.match(r"^/nix/store/[^/]+-home-manager-files/", os.readlink(target)):
            continue
        raise ValueError(f"Fish target is not managed by Home Manager: {target}")


def main():
    parser = argparse.ArgumentParser(description="List shared and local Fish configuration files.")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--previous-home-files", type=Path)
    parser.add_argument("--check-targets", type=Path)
    parser.add_argument("--allow-removals", action="store_true")
    args = parser.parse_args()
    if args.allow_removals and args.previous_home_files is None:
        parser.error("--allow-removals requires --previous-home-files")
    try:
        entries = discover(args.root.resolve())
        if args.previous_home_files is not None:
            if not args.previous_home_files.is_dir():
                raise ValueError(f"Previous Home Manager files are unavailable: {args.previous_home_files}")
            check_removals(entries, args.previous_home_files, args.allow_removals)
        if args.check_targets is not None:
            check_targets(entries, args.check_targets)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"Fish file discovery failed: {error}", file=sys.stderr)
        return 1
    json.dump(entries, sys.stdout, indent=2)
    print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
