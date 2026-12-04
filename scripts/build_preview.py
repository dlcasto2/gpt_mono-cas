#!/usr/bin/env python3
"""Restore the original source and generate a separately labelled 2.7 preview."""
import base64
import gzip
from pathlib import Path
from knowledge_pack import generate

root = Path(__file__).resolve().parents[1]
prefix = root / "assets/source/GPT-MONO-2.6.lua.gz.b64.part"
source = gzip.decompress(base64.b64decode(
    b"".join(Path(str(prefix) + str(i)).read_bytes() for i in range(2))
)).decode("utf-8")
anchor = "local function sendMessage()"
if source.count(anchor) != 1:
    raise SystemExit("Unexpected upstream source layout")
template = root / "preview/note-template.tns"
template_source = "local noteTemplate = nil"
if template.exists():
    data = template.read_bytes()
    if not 64 <= len(data) <= 128 * 1024:
        raise SystemExit("Invalid notes template size")
    template_source = 'local noteTemplate = "' + ''.join(chr(92) + ("%03d" % b) for b in data) + '"'
source = source.replace(anchor, template_source + "\n" + generate(root) + "\n" + (root / "upgrades/engine27.lua").read_text() + "\n" + (root / "upgrades/app_context.lua").read_text() + "\n" + (root / "upgrades/cpp_context.lua").read_text() + "\n" + anchor)
source = source.replace("GPT-MONO 2.6", "GPT-MONO 2.7 preview")
out = root / "preview"
out.mkdir(exist_ok=True)
(out / "GPT-MONO-2.7.lua").write_text(source, encoding="utf-8")
print("Generated source-only preview:", out / "GPT-MONO-2.7.lua")
