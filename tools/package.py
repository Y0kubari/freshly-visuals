"""Build the Iris ZIP from a checkout using Python 3.10+."""
import hashlib
import json
import re
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
VERSION = "1.0.0-beta.2"
out = ROOT / "dist" / f"Freshly-Visuals-26.3-{VERSION}.zip"
files = {
    "LICENSE", "NOTICE.md", "Glowing-source/LICENSE", "Glowing-source/NOTICE.txt",
    "Glowing-source/Glowing-OF.zip", "Glowing-source/build.py",
}
for path in (ROOT / "shaders").rglob("*"):
    if not path.is_file():
        continue
    name = path.relative_to(ROOT).as_posix()
    if path.suffix not in {".fsh", ".vsh", ".csh", ".glsl", ".properties", ".lang", ".json", ".png"}:
        raise ValueError(name)
    files.add(name)

for folder in ("shaders", "shaders/world1", "shaders/world-1"):
    for stage in ("final.fsh", "final.vsh", "gbuffers_terrain.fsh", "gbuffers_terrain.vsh"):
        if f"{folder}/{stage}" not in files:
            raise ValueError(f"{folder}/{stage}")
for required in ("shaders/shaders.properties", "shaders/lib/glowing_lut.png",
                 "shaders/lang/en_us.lang", "shaders/lang/ru_ru.lang"):
    if required not in files:
        raise ValueError(required)

data = {}
for name in sorted(files):
    path = ROOT / name
    raw = path.read_bytes()
    if path.suffix not in {".zip", ".png"} and name != "Glowing-source/LICENSE":
        raw = raw.replace(b"\r\n", b"\n")
        text = raw.decode("utf-8")
        if path.suffix == ".json":
            json.loads(text)
        for ref in re.findall(r'^\s*#include\s+"([^"]+)"', text, re.M):
            target = "shaders" + ref if ref.startswith("/") else (Path(name).parent / ref).as_posix()
            if target not in files:
                raise ValueError(f"{name} -> {ref}")
    data[name] = raw

with ZipFile(ROOT / "Glowing-source/Glowing-OF.zip") as original:
    if original.testzip() or original.read("LICENSE") != data["Glowing-source/LICENSE"]:
        raise ValueError("Check Glowing-OF source and license")

out.parent.mkdir(exist_ok=True)
with ZipFile(out, "w") as archive:
    for name, raw in data.items():
        entry = ZipInfo(name)
        entry.create_system = 3
        entry.external_attr = 0o100644 << 16
        archive.writestr(entry, raw, compress_type=ZIP_DEFLATED, compresslevel=9)
with ZipFile(out) as archive:
    if archive.testzip() or archive.namelist() != list(data):
        raise ValueError("Invalid archive")
digest = hashlib.sha256(out.read_bytes()).hexdigest()
out.with_suffix(".zip.sha256").write_text(f"{digest}  {out.name}\n", encoding="ascii", newline="\n")
print(out.name, len(data), digest)
