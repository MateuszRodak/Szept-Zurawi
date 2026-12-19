"""Resolve pinned desktop tools without modifying system installations."""
import argparse
import hashlib
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass

ROOT = Path(__file__).resolve().parents[1]
LOCAL = ROOT / ".local"


@dataclass(frozen=True)
class Tool:
    name: str
    version: str
    binary: str
    url: str
    digest: str
    pattern: str

    @property
    def archive(self):
        return LOCAL / self.url.split("/")[-1]

    @property
    def link(self):
        return LOCAL / self.name

    @property
    def record(self):
        return LOCAL / (".managed-" + self.name)


GODOT = Tool("godot", "4.8 stable", "Godot_v4.8-stable_linux.x86_64",
             "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip",
             "df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893",
             r"4\.8(?:\.0)?\.stable(?:\.|$)")
BLENDER = Tool("blender", "4.5.18 LTS", "blender-4.5.18-linux-x64/blender",
               "https://download.blender.org/release/Blender4.5/blender-4.5.18-linux-x64.tar.xz",
               "1109ac2261edee8d1074283ddefc6f150a7590e1d6c73ac00144ce64cc81ffad",
               r"Blender 4\.5\.18(?: LTS)?$")


def valid_archive(tool, path):
    if path.is_symlink() or not path.is_file():
        return False
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest() == tool.digest


def output(*cmd):
    try:
        return subprocess.check_output(cmd, stderr=subprocess.STDOUT, text=True,
                                       errors="replace", timeout=12).strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def compatible(tool, path):
    if not path.is_file() or not os.access(path, os.X_OK):
        return False
    version = output(str(path), "--version").partition("\n")[0]
    if re.match(tool.pattern, version):
        return True
    print(f"Pomijam {path} ({version[:100] or 'błąd uruchomienia, sprawdź biblioteki przez ldd'})")
    return False


def candidates(tool):
    key = "SZEPT_" + tool.name.upper()
    if os.getenv(key):
        path = Path(os.environ[key]).expanduser()
        if not path.is_absolute() or not compatible(tool, path):
            raise ValueError(f"{key} wymaga pełnej ścieżki do wersji {tool.version}")
        yield path.resolve()
        return
    yield tool.link
    yield LOCAL / tool.binary
    for name in (("godot", "godot4") if tool == GODOT else ("blender",)):
        for directory in os.get_exec_path():
            if os.path.isabs(directory):
                yield Path(directory) / name


def managed(tool):
    if not tool.link.is_symlink():
        return False
    target = os.readlink(tool.link)
    return target == tool.binary or (tool.record.is_file() and not tool.record.is_symlink()
                                     and tool.record.read_text() == target)


def plan(tool, offline, required):
    print(f"{tool.name} • {tool.version}")
    seen = set()
    for path in candidates(tool):
        real = path.resolve()
        if real in seen or not real.is_file():
            continue
        seen.add(real)
        if compatible(tool, path):
            if tool.link.is_file() and tool.link.resolve() == real:
                path = tool.link
            if path != tool.link and os.path.lexists(tool.link) and not managed(tool):
                raise ValueError(f"Chroniony plik lub dowiązanie {tool.link}")
            print(f"  użyję {path} → {real}")
            return path
    if os.path.lexists(tool.link) and not managed(tool):
        raise ValueError(f"Chroniony plik lub dowiązanie {tool.link}")
    destination = LOCAL / Path(tool.binary).parts[0]
    if os.path.lexists(destination):
        raise ValueError(f"Sprawdź istniejącą instalację {destination}. Pozostawiono bez zmian.")
    if valid_archive(tool, tool.archive):
        print(f"  rozpakuję zweryfikowane {tool.archive.name}")
    elif os.path.lexists(tool.archive):
        raise ValueError(f"Niewłaściwe archiwum lub dowiązanie {tool.archive}. Sprawdź SHA-256.")
    elif offline:
        raise ValueError(f"Offline • brakuje {tool.archive.name}")
    else:
        required["curl"] = "curl ca-certificates"
        size = 64 if tool == GODOT else 361
        print(f"  do pobrania {tool.archive.name} (~{size} MiB)")
    required.update({"unzip": "unzip"} if tool == GODOT else {"tar": "tar", "xz": "xz-utils"})
    return None


def install(tool, path):
    if path == tool.link:
        return
    with tempfile.TemporaryDirectory(dir=LOCAL) as directory:
        stage = Path(directory)
        if path is None:
            archive = tool.archive
            if not archive.exists():
                part = stage / "download"
                subprocess.run(["curl", "-q", "-fLsS", "--retry", "3", "--proto", "=https",
                                tool.url, "-o", part], check=True)
                if not valid_archive(tool, part):
                    raise ValueError(f"Błędna suma SHA-256 • {archive.name}")
                os.link(part, archive)
            if tool == GODOT:
                subprocess.run(["unzip", "-q", archive, "-d", stage], check=True)
            else:
                subprocess.run(["tar", "-xf", archive, "-C", stage], check=True)
            if not compatible(tool, stage / tool.binary):
                raise ValueError(f"Nie można uruchomić {tool.name}")
            top = Path(tool.binary).parts[0]
            (stage / top).rename(LOCAL / top)
            path = LOCAL / tool.binary
        target = tool.binary if path == LOCAL / tool.binary else str(path)
        if os.path.lexists(tool.link) and not managed(tool):
            raise ValueError(f"Chronione {tool.link}")
        link = stage / "link"
        link.symlink_to(target)
        record = stage / "target"
        record.write_text(target)
        link.replace(tool.link)
        record.replace(tool.record)


def diagnostics():
    print(f"{platform.system()} {platform.machine()} • Python {platform.python_version()}")
    if not (os.getenv("DISPLAY") or os.getenv("WAYLAND_DISPLAY")):
        print("Brak sesji graficznej. Import headless pozostaje dostępny.")
    else:
        info = output("glxinfo", "-B")
        print(next((s for s in info.splitlines() if "OpenGL core profile version" in s),
                   "Nie potwierdzono OpenGL (opcjonalne mesa-utils)."))
    for font in ("DejaVu Sans", "DejaVu Serif", "URW Palladio L"):
        result = output("fc-match", "-f", "%{family}", font)
        print(f"Font {font} → {result or 'brak diagnostyki fontconfig'}")


def main():
    parser = argparse.ArgumentParser(allow_abbrev=False)
    modes = parser.add_mutually_exclusive_group()
    for mode in ("play", "dev", "full"):
        modes.add_argument("--" + mode, dest="mode", action="store_const", const=mode)
    actions = parser.add_mutually_exclusive_group()
    actions.add_argument("--check", action="store_true", help="tylko diagnostyka")
    actions.add_argument("--clean-cache", action="store_true", help="usuń sprawdzone archiwa instalatorów")
    parser.add_argument("--offline", action="store_true", help="bez pobierania")
    args = parser.parse_args()
    if platform.system() != "Linux" or platform.machine() != "x86_64":
        parser.error("Wymagany Linux x86-64")
    if LOCAL.is_symlink():
        parser.error("Katalog .local nie może być dowiązaniem")
    tools = [GODOT] if args.mode in ("play", "dev") else [GODOT, BLENDER]
    if args.clean_cache:
        for tool in tools:
            if valid_archive(tool, tool.archive) and compatible(tool, LOCAL / tool.binary):
                tool.archive.unlink()
                print(f"Usunięto {tool.archive.name}")
        return
    if args.check:
        diagnostics()
    required = {"ss": "iproute2", "tee": "coreutils", "grep": "grep"}
    if args.mode != "play":
        required.update(git="git", zstd="zstd")
    plans = []
    errors = []
    for tool in tools:
        try:
            plans.append((tool, plan(tool, args.offline, required)))
        except ValueError as exc:
            errors.append(str(exc))
    missing = [pkg for cmd, pkg in required.items() if not shutil.which(cmd)]
    if missing:
        errors.append("Brakujące pakiety Ubuntu • " + " ".join(missing))
    if errors:
        raise ValueError("\n".join(errors))
    if args.check:
        print("Dostępne polecenia • " + ", ".join(required))
        print("Diagnostyka zakończona. Nie wykonano instalacji.")
        return
    for folder in (LOCAL, ROOT / "logs", ROOT / "builds", ROOT / "blender/previews"):
        folder.mkdir(parents=True, exist_ok=True)
    for tool, path in plans:
        install(tool, path)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        sys.exit(str(error))
