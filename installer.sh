#!/usr/bin/env bash
set -euo pipefail

bundle="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec python3 - "$bundle" "$@" <<'PY'
import argparse
import os
from pathlib import Path
import platform
import shutil
import stat
import subprocess
import sys
import tempfile

parser = argparse.ArgumentParser(description="Restore the KDE Plasma desktop from these dotfiles.")
parser.add_argument("--dry-run", action="store_true", help="preview changes without writing")
parser.add_argument("--target", type=Path, default=Path.home(), help="target home directory")
parser.add_argument("--packages", action="store_true", help="install desktop dependencies with APT")
args = parser.parse_args(sys.argv[2:])
if os.geteuid() == 0:
    parser.error("Run the installer as your regular user without sudo.")

source = Path(sys.argv[1]) / "home"
target = args.target.expanduser().resolve()
if target == source or source in target.parents:
    parser.error("The target must be outside the source files.")
if target.exists() and not target.is_dir():
    parser.error("The target must be a directory.")

directories = []
files = []
for folder, children, names in os.walk(source):
    folder = Path(folder)
    for name in sorted(children + names):
        item = folder / name
        relative = item.relative_to(source)
        if relative == Path(".local/bin/starship") and platform.machine() != "x86_64":
            print("The bundled Starship binary requires x86_64. Install Starship for your architecture.")
            continue
        destination = target / relative
        is_directory = item.is_dir() and not item.is_symlink()
        if is_directory:
            if destination.is_symlink() or (destination.exists() and not destination.is_dir()):
                parser.error(f"Expected a directory at {destination}")
            directories.append(destination)
        else:
            if os.path.lexists(destination) and not (
                destination.is_symlink() or stat.S_ISREG(destination.stat().st_mode)
            ):
                parser.error(f"Expected a file at {destination}")
            files.append((item, relative))

if not files:
    parser.error("No desktop files were found alongside installer.sh.")

if args.packages:
    packages = (source.parent / "system/desktop-packages.txt").read_text().split()
    if args.dry_run:
        print("Desktop packages:", " ".join(packages))
    else:
        system = dict(
            line.strip().split("=", 1)
            for line in Path("/etc/os-release").read_text().splitlines()
            if "=" in line and not line.startswith("#")
        )
        if (system.get("ID", "").strip('"'), system.get("VERSION_ID", "").strip('"')) != ("debian", "13"):
            parser.error("--packages supports Debian 13.")
        subprocess.run(["sudo", "apt-get", "install", *packages], check=True)

existing = [(item, rel) for item, rel in files if os.path.lexists(target / rel)]
print(f"Target: {target}")
print(f"Files and links: {len(files)}. Existing items to back up: {len(existing)}.")
if args.dry_run:
    sys.exit(0)

target.mkdir(parents=True, exist_ok=True)
if existing:
    backup = Path(tempfile.mkdtemp(prefix=".kde-dotfiles-backup-", dir=target))
    for _, relative in existing:
        saved = backup / relative
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(target / relative, saved, follow_symlinks=False)
    print(f"Backup of previous files: {backup}", flush=True)

for directory in directories:
    directory.mkdir(exist_ok=True)
for item, relative in files:
    destination = target / relative
    with tempfile.TemporaryDirectory(prefix=".kde-dotfiles-", dir=destination.parent) as temp:
        staged = Path(temp) / "file"
        shutil.copy2(item, staged, follow_symlinks=False)
        if not item.is_symlink() and (relative.parts[0] == ".config" or relative.parts[:2] == (".local", "state")):
            content = staged.read_bytes()
            marker = b"@DOTFILES_HOME@"
            if marker in content:
                staged.write_bytes(content.replace(marker, os.fsencode(target)))
        os.replace(staged, destination)

print("Configuration installed. Sign in to Plasma to load it.")
PY
