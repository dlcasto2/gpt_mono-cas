#!/usr/bin/env python3
from pathlib import Path
import subprocess
import tempfile

root=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as temp:
    work=Path(temp)
    docs=work/"documents"
    docs.mkdir()
    binary=work/"installer"
    subprocess.run(["cc","-std=c99","-Wall","-Wextra","-Werror","-DMONO_INSTALL_HOST",
                    '-DDOCROOT="'+str(docs)+'/"',str(root/"native/mono_installer.c"),"-o",str(binary)],check=True)
    name="GPT-MONO-All-in-One.tns"
    original=(root/"preview"/name).read_bytes()
    (docs/name).write_bytes(original)
    subprocess.run([str(binary)],check=True)
    pairs=[("GPT-MONO-2.7.tns","preview"),("monodocs.luax.tns","native"),
           ("MonoProgramTemplate.tns","native"),("MonoKnowledge.tns","preview")]
    for name2,directory in pairs:
        assert (docs/name2).read_bytes()==(root/directory/name2).read_bytes(),name2
    assert subprocess.run([str(binary)]).returncode!=0
    for name2,directory in pairs:
        assert (docs/name2).read_bytes()==(root/directory/name2).read_bytes()
        (docs/name2).unlink()
    # Destroy first record length, triggering rollback after partial installation.
    import struct
    magic,start,a,b,c,d,e=struct.unpack("<8s6I",original[-32:])
    broken=bytearray(original)
    broken[start+a+b+c]=0
    (docs/name).write_bytes(broken)
    assert subprocess.run([str(binary)]).returncode!=0
    assert sorted(p.name for p in docs.iterdir())==[name]
print("Installer extraction, no-overwrite and rollback passed.")
