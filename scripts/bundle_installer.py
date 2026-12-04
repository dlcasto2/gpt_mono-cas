#!/usr/bin/env python3
"""Bundle a native installer with compact streaming payloads."""
import argparse
from pathlib import Path
import struct

def bundle(loader, core, extension, template, database, license_file, output):
    prefix=loader.read_bytes()
    db=database.read_bytes()
    assert len(db)==24576*256
    packed=bytearray()
    last=b""
    for i in range(0,len(db),256):
        key=db[i:i+80].split(b"\0",1)[0]
        value=db[i+80:i+256].split(b"\0",1)[0]
        assert 0<len(key)<=79 and 0<len(value)<=175 and key>last
        packed.extend(bytes((len(key),len(value)))+key+value)
        last=key
    parts=[core.read_bytes(),extension.read_bytes(),template.read_bytes(),bytes(packed),license_file.read_bytes()]
    assert 64<=len(parts[0])<=512*1024
    assert all(0<len(p)<=128*1024 for p in parts[1:3])
    assert parts[4]
    result=prefix+b"".join(parts)+struct.pack("<8s6I",b"MONOINS1",len(prefix),*map(len,parts))
    assert len(result)<=4*1024*1024, "Installer exceeds conservative storage budget"
    output.write_bytes(result)
    print(f"All-in-one installer: {len(result)} bytes; installed database: {len(db)} bytes")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    for name in ("loader","core","extension","template","database","license","output"):
        p.add_argument(name,type=Path)
    a=p.parse_args()
    bundle(a.loader,a.core,a.extension,a.template,a.database,a.license,a.output)
