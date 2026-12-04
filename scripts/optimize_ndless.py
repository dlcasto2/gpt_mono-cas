#!/usr/bin/env python3
"""Compile trusted Ndless C/C++ source with a GPT-MONO optimization profile."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

FLAGS = {"size": "-Os", "speed": "-O2", "memory": "-Os", "balanced": "-O2"}

def recipe(path):
    lines = path.read_text(encoding="ascii").splitlines()
    if not lines or lines[0] != "MONO-CBUILD-1":
        raise ValueError("Unknown recipe format")
    fields = {}
    for line in lines[1:]:
        key, value = line.split("=", 1)
        if key in fields:
            raise ValueError("Duplicate recipe field")
        fields[key] = value
    if set(fields) != {"name", "language", "profile", "target", "format"}:
        raise ValueError("Unexpected recipe fields")
    if (not re.fullmatch(r"[A-Za-z0-9_-]{1,24}", fields["name"])
            or fields["language"] not in {"c", "cpp"}
            or fields["profile"] not in FLAGS or fields["target"] != "classic"
            or fields["format"] != "source"):
        raise ValueError("Invalid recipe")
    return fields

def run(*args):
    subprocess.run(list(map(str, args)), check=True, stdout=sys.stderr)

def compile_app(sources, includes, profile, output, name, default_language=None):
    flag = "-O0" if profile == "baseline" else FLAGS[profile]
    with tempfile.TemporaryDirectory(prefix="mono-build-") as tmp:
        work = Path(tmp)
        objs = []
        uses_cpp = False
        for i, src in enumerate(sources):
            src = src.resolve(strict=True)
            suffix = src.name.removesuffix(".tns")
            ext = Path(suffix).suffix.lower()
            language = {".c": "c", ".cpp": "cpp", ".cc": "cpp", ".cxx": "cpp"}.get(ext, default_language)
            if language not in {"c", "cpp"}:
                raise ValueError("Unsupported source: " + str(src))
            obj = work / f"{i}.o"
            uses_cpp = uses_cpp or language == "cpp"
            compiler = "nspire-gcc" if language == "c" else "nspire-g++"
            args = [compiler, "-x", "c" if language == "c" else "c++",
                    "-marm", flag, "-Wall", "-Wextra", "-fstack-usage",
                    "-ffunction-sections", "-fdata-sections", "-I", src.parent]
            for inc in includes:
                args += ["-I", inc.resolve(strict=True)]
            run(*args, "-c", src, "-o", obj)
            objs.append(obj)
        elf, zehn, tns = work / "app.elf", work / "app.zehn", work / "app.tns"
        run("nspire-g++" if uses_cpp else "nspire-ld", *objs, "-Wl,--gc-sections", "-o", elf)
        run("genzehn", "--input", elf, "--output", zehn, "--name", name,
            "--240x320-support", "true")
        run("make-prg", zehn, tns)
        stack = "\n".join(p.read_text(errors="replace") for p in sorted(work.glob("*.su")))
        binary = tns.read_bytes()
        if not binary:
            raise ValueError("Empty TNS")
        if output is not None:
            with output.open("xb") as f:
                f.write(binary)
        return {"profile": profile, "compiler_flag": flag, "tns_bytes": len(binary),
                "elf_bytes": elf.stat().st_size, "static_stack_report": stack}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("sources", type=Path, nargs="+")
    p.add_argument("--recipe", type=Path)
    p.add_argument("--profile", choices=FLAGS, default=None)
    p.add_argument("--include", action="append", type=Path, default=[])
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--compare", action="store_true")
    a = p.parse_args()
    fields = recipe(a.recipe) if a.recipe else {}
    profile = a.profile or fields.get("profile", "balanced")
    name = fields.get("name", a.output.stem)
    if not re.fullmatch(r"[A-Za-z0-9_-]{1,32}", name):
        p.error("Invalid application name")
    if a.output.exists():
        p.error("Output already exists")
    a.output.parent.mkdir(parents=True, exist_ok=True)
    base = compile_app(a.sources, a.include, "baseline", None, name, fields.get("language")) if a.compare else None
    result = compile_app(a.sources, a.include, profile, a.output, name, fields.get("language"))
    print(json.dumps({"optimized": result, "baseline": base}, indent=2))

if __name__ == "__main__":
    main()
