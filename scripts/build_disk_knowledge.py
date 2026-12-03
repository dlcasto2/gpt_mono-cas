#!/usr/bin/env python3
"""Create a sorted on-device reference index from curated TSV files."""
import argparse
from pathlib import Path
import re

def build(paths, output):
    records = {}
    for path in paths:
        for lineno, line in enumerate(path.read_text(encoding="ascii").splitlines(), 1):
            if not line or line.startswith("#"):
                continue
            category, key, value = line.split("\t")
            if not re.fullmatch(r"[a-z0-9][a-z0-9 '\\-]{0,78}", key):
                raise ValueError(f"{path}:{lineno}: invalid key")
            if not value or len(value) > 175 or not value.isprintable():
                raise ValueError(f"{path}:{lineno}: invalid value")
            if key in records:
                raise ValueError(f"Duplicate key: {key}")
            records[key] = value
    if not 1 <= len(records) <= 32768:
        raise ValueError("Pack must contain 1-32768 unique records")
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("wb") as f:
        for key, value in sorted(records.items()):
            f.write(key.encode("ascii").ljust(80, b"\0"))
            f.write(value.encode("ascii").ljust(176, b"\0"))
    print(f"{len(records)} records; {output.stat().st_size} bytes")

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("inputs", nargs="+", type=Path)
    p.add_argument("-o", "--output", required=True, type=Path)
    args = p.parse_args()
    build(args.inputs, args.output)
