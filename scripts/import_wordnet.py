#!/usr/bin/env python3
"""Import short English WordNet glosses, retaining curated records first."""
import argparse
from pathlib import Path
import re
from build_disk_knowledge import build

def import_wordnet(directory, curated, output, count=24576):
    reserved = {line.split("\t")[1] for line in curated.read_text(encoding="ascii").splitlines()
                if line and not line.startswith("#")}
    candidates = {}
    for kind in ("noun", "verb", "adj", "adv"):
        with (directory / ("data." + kind)).open("rb") as data:
            for line in (directory / ("index." + kind)).read_text(encoding="ascii").splitlines():
                if not line or line.startswith(" "):
                    continue
                fields = line.split()
                key = fields[0].replace("_", " ").lower()
                if key in reserved or not re.fullmatch(r"[a-z0-9][a-z0-9 '\-]{0,78}", key):
                    continue
                pointers = int(fields[3])
                senses, tagged = map(int, fields[4+pointers:6+pointers])
                offset = int(fields[6+pointers])
                data.seek(offset)
                raw = data.readline().decode("ascii", errors="replace")
                if "|" not in raw:
                    continue
                gloss = raw.split("|", 1)[1].strip()
                # Examples are optional; prefer a complete short definition.
                gloss = re.split(r';\s*"', gloss, maxsplit=1)[0].strip()
                if not gloss or len(gloss)>175 or not gloss.isascii() or not gloss.isprintable():
                    continue
                rank = (-tagged, -senses, len(key), key, kind)
                if key not in candidates or rank < candidates[key][0]:
                    candidates[key] = (rank, gloss)
    if count < len(reserved) or count > 32768:
        raise ValueError("Invalid record target")
    selected = sorted(candidates.items(), key=lambda x:x[1][0])[:count-len(reserved)]
    if len(selected)+len(reserved)!=count:
        raise ValueError("Not enough eligible WordNet entries")
    output.parent.mkdir(parents=True, exist_ok=True)
    extra=output.parent/"wordnet-selected.tsv"
    extra.write_text("".join("wordnet\t"+key+"\t"+value[1]+"\n" for key,value in selected),encoding="ascii")
    build([curated,extra],output)
    assert output.stat().st_size == count*256

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--wordnet",type=Path,required=True)
    parser.add_argument("--curated",type=Path,required=True)
    parser.add_argument("--output",type=Path,required=True)
    parser.add_argument("--count",type=int,default=24576)
    args=parser.parse_args()
    import_wordnet(args.wordnet,args.curated,args.output,args.count)
