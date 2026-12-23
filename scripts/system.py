"""Copias independientes del sistema. Solo collect lee archivos del proyecto."""
import base64
import fcntl
import json
import os
from pathlib import Path
import re
import secrets
import stat
import sys
import tempfile


ROOT = Path("/private/var/root" if sys.platform == "darwin" else "/root")
PRIVATE = Path("/opt/dotfiles/0")
BACKUPS = PRIVATE / "backups"
HELP = Path("/opt/help")
SOURCES = {
    HELP / "createcert": "opt/help/createcert",
    HELP / "pscredential": "opt/help/pscredential",
    PRIVATE / "root.sh": "opt/dotfiles/root.sh",
    PRIVATE / "aliases.sh": "opt/dotfiles/aliases.sh",
    ROOT / ".nanorc": "home/nanorc",
    ROOT / ".vimrc": "home/vimrc",
    ROOT / ".config/htop/htoprc": "config/htop/htoprc",
    ROOT / ".config/starship.toml": "config/starship.toml",
    ROOT / ".Xdefaults": "home/Xdefaults",
    ROOT / ".config/kitty/kitty.conf": "config/kitty/kitty.conf",
    ROOT / ".config/kitty/color.ini": "config/kitty/color.ini",
}
ENTRIES = {ROOT / ".bashrc", ROOT / ".zshrc"}
ENTRY = b'case $- in *i*) . /opt/dotfiles/0/root.sh ;; esac\n'


def encode(data, mode):
    return [base64.b64encode(data).decode("ascii"), mode]


def collect(helps, root, shells, desktop):
    repo = Path(__file__).resolve().parents[1]
    result = {}
    for dest, rel in SOURCES.items():
        shared = dest.parent == HELP
        if (helps if shared else root) != "1":
            continue
        if desktop != "1" and (dest.name == ".Xdefaults" or dest.parent.name == "kitty"):
            continue
        if dest.name == ".Xdefaults" and sys.platform == "darwin":
            continue
        src = repo / rel
        if src.resolve() != src or not src.is_file():
            raise ValueError(f"Origen inválido: {src}")
        data = src.read_bytes()
        if dest.name == "kitty.conf":
            data = data.replace(b"shell zsh\n", b"")
        result[str(dest)] = encode(data, 0o644 if shared else 0o600)
    if root == "1":
        for shell in ("bash", "zsh"):
            if shells in ("both", shell):
                result[str(ROOT / f".{shell}rc")] = encode(ENTRY, 0o600)
    return result


def directory(path):
    # Nunca seguir enlaces, incluso si solo un directorio intermedio es ajeno.
    for parent in reversed((path, *path.parents)):
        public = parent in (Path("/opt"), Path("/opt/dotfiles"), HELP)
        if not parent.exists():
            parent.mkdir(mode=0o755 if public else 0o700)
        info = parent.lstat()
        if not stat.S_ISDIR(info.st_mode) or info.st_uid or info.st_mode & 0o022:
            raise ValueError(f"Directorio de sistema inseguro: {parent}")
        if parent in (PRIVATE, BACKUPS) and info.st_mode & 0o077:
            raise ValueError(f"Directorio privado accesible a terceros: {parent}")


def current(path):
    directory(path.parent)
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    if not stat.S_ISREG(info.st_mode) or info.st_uid or info.st_nlink != 1:
        raise ValueError(f"Se conserva el archivo ajeno, especial o enlazado: {path}")
    return encode(path.read_bytes(), info.st_mode & 0o777)


def replace(path, value):
    if value is None:
        path.unlink(missing_ok=True)
        return
    data, mode = value
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        try:
            tmp.write(base64.b64decode(data, validate=True))
            tmp.flush()
            os.fchmod(tmp.fileno(), mode)
            os.fsync(tmp.fileno())
            os.replace(tmp.name, path)
        finally:
            Path(tmp.name).unlink(missing_ok=True)


def apply_changes(values, restoring=False):
    if not values or not set(values) <= {str(p) for p in set(SOURCES) | ENTRIES}:
        raise ValueError("Inventario de sistema inválido")
    before = {}
    for name, value in values.items():
        path = Path(name)
        if not restoring:
            mode = 0o644 if path.parent == HELP else 0o600
            if not value or value[1] != mode or not base64.b64decode(value[0], validate=True):
                raise ValueError(f"Contenido inválido: {name}")
        old = current(path)
        if old != value:
            before[name] = old
    if not before:
        print("Sistema sin cambios")
        return
    key = secrets.token_hex(8)
    with (BACKUPS / key).open("x") as out:
        json.dump(before, out)
        out.flush()
        os.fsync(out.fileno())
    print(f"Respaldo del sistema: {key}", flush=True)
    done = []
    try:
        for name in before:
            replace(Path(name), values[name])
            done.append(name)
    except Exception:
        for name in reversed(done):
            replace(Path(name), before[name])
        raise


def main(args):
    if args[0] == "collect":
        print(json.dumps(collect(*args[1:])))
        return
    if os.geteuid() != 0:
        raise PermissionError("Se requieren permisos de sistema")
    os.umask(0o022)
    directory(BACKUPS)
    with (BACKUPS / ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if args == ["apply"]:
            apply_changes(json.load(sys.stdin))
        elif len(args) == 2 and args[0] == "restore" and re.fullmatch("[0-9a-f]{16}", args[1]):
            apply_changes(json.loads((BACKUPS / args[1]).read_text()), restoring=True)
        else:
            raise ValueError("Operación de sistema inválida")


if __name__ == "__main__":
    main(sys.argv[1:])
