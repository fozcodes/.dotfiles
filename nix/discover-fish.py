#!/usr/bin/env python3

import argparse
import json
import os
from pathlib import Path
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


def main():
    parser = argparse.ArgumentParser(description="List shared and local Fish configuration files.")
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = parser.parse_args()
    try:
        entries = discover(args.root.resolve())
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"Fish file discovery failed: {error}", file=sys.stderr)
        return 1
    json.dump(entries, sys.stdout, indent=2)
    print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
