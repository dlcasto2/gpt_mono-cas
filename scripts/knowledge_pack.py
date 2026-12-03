#!/usr/bin/env python3
"""Build bounded, sorted Lua reference shards from original TSV entries."""
from pathlib import Path
import re

def quote(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

def generate(root):
    entries = {}
    for line in (root / "knowledge/reference.tsv").read_text(encoding="ascii").splitlines():
        if not line or line.startswith("#"):
            continue
        category, key, value = line.split("\t")
        if not re.fullmatch(r"[a-z][a-z0-9 ]{0,39}", key):
            raise ValueError("Invalid key: " + key)
        if not re.fullmatch(r"[a-z]+", category) or not 1 <= len(value) <= 180 or key in entries:
            raise ValueError("Invalid or duplicate entry: " + key)
        entries[key] = (category, value)
    if len(entries) > 4096:
        raise ValueError("Preview entry limit exceeded")
    shards = {}
    for key, (category, value) in sorted(entries.items()):
        shards.setdefault(key[0], []).append(key + "\t" + category + "\t" + value)
    lines = ["local referenceShards = {"]
    for letter, records in sorted(shards.items()):
        payload = "\\n".join(quote(record).replace("\t", "\\t")[1:-1] for record in records)
        if len(payload) > 65536:
            raise ValueError("Shard exceeds 64 KiB")
        lines.append('    ["' + letter + '"] = "' + payload + '",')
    lines.append("}")
    return "\n".join(lines)
