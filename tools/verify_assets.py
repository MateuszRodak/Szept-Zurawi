"""Check the tracked asset pipeline. Optional cleanup only touches known path metadata."""
import argparse
import json
import re
import subprocess
from pathlib import Path

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--clean", action="store_true", help="strip local Blender home and PNG File fields")
args = parser.parse_args()
tracked = set(subprocess.check_output(["git", "ls-files", "-z"], cwd=root).decode().split("\0"))
errors = [name for name in tracked if name and not (root / name).is_file()]


def strip_filename(data):
    out = bytearray(data[:8])
    i = 8
    while i < len(data):
        end = i + 12 + int.from_bytes(data[i:i+4], "big")
        if end > len(data):
            raise ValueError("Invalid PNG chunk")
        if not data[i+4:end].startswith(b"tEXtFile\0/home/"):
            out.extend(data[i:end])
        i = end
    return bytes(out)


def zstd(data, mode):
    return subprocess.check_output(["zstd", mode], input=data)


for folder in ("game", "blender", "tools"):
    for path in (root / folder).rglob("*"):
        rel = path.relative_to(root).as_posix()
        if ".godot" in path.parts or "__pycache__" in path.parts or not path.is_file():
            continue
        if re.search(r"\.blend\d+$", rel):
            continue
        if rel not in tracked or not path.stat().st_size:
            errors.append(rel)
            continue
        ext = path.suffix
        if ext == ".gd" and rel + ".uid" not in tracked:
            errors.append(rel + ".uid")
        if folder == "game" and ext in {".glb", ".wav", ".png", ".svg", ".ogg", ".webp"}:
            if rel + ".import" not in tracked:
                errors.append(rel + ".import")
        if ext == ".import":
            source = rel.removesuffix(".import")
            if source not in tracked or f'source_file="res://{source[5:]}"' not in path.read_text():
                errors.append(rel)
        if ext == ".glb":
            data = path.read_bytes()
            doc = json.loads(data[20:20+int.from_bytes(data[12:16], "little")])
            for entry in doc.get("images", []) + doc.get("buffers", []):
                if "uri" in entry and not entry["uri"].startswith("data:"):
                    errors.append(rel)
        if ext in {".blend", ".png"}:
            raw = path.read_bytes()
            data = zstd(raw, "-dcf") if ext == ".blend" else raw
            if args.clean and b"/home/" in data:
                if ext == ".blend":
                    home = str(Path.home()).encode()
                    # Preserve every block offset and only replace the exact NUL-terminated home.
                    if home.startswith(b"/home/") and home + b"\0" in data:
                        data = data.replace(home + b"\0", b"//".ljust(len(home)+1, b"\0"))
                        packed = zstd(data, "-qc")
                        if zstd(packed, "-dc") != data:
                            raise ValueError(rel)
                        path.write_bytes(packed)
                else:
                    data = strip_filename(data)
                    path.write_bytes(data)
            if b"/home/" in data:
                errors.append(rel)
if errors:
    raise SystemExit("Check assets\n" + "\n".join(errors))
print("PASS tracked sources, import paths, embedded GLB resources and local path check")
