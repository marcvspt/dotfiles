"""Copias independientes del sistema. Solo collect lee archivos del proyecto."""
import base64
import fcntl
import hashlib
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
    ROOT / ".p10k.zsh": "home/p10k.zsh",
    ROOT / ".config/htop/htoprc": "config/htop/htoprc",
    ROOT / ".config/starship.toml": "config/starship.toml",
    ROOT / ".Xdefaults": "home/Xdefaults",
    ROOT / ".config/kitty/kitty.conf": "config/kitty/kitty.conf",
    ROOT / ".config/kitty/color.ini": "config/kitty/color.ini",
}
ENTRIES = {ROOT / ".bashrc", ROOT / ".zshrc"}
TREES = {
    ROOT / ".config/nvim": "nvim",
    PRIVATE / "powerlevel10k": "powerlevel10k",
    ROOT / ("Library/Fonts/DotfilesFiraCode" if sys.platform == "darwin"
            else ".local/share/fonts/DotfilesFiraCode"): "fonts",
}
LINKS = {p: PRIVATE / "home" / p.relative_to(ROOT)
         for p in set(SOURCES) | ENTRIES if ROOT in p.parents}
ENTRY = b'case $- in *i*) . /opt/dotfiles/0/root.sh ;; esac\n'


def encode(data, mode):
    return [base64.b64encode(data).decode("ascii"), mode]


def collect(helps, root, shells, desktop, bundle=""):
    repo = Path(__file__).resolve().parents[1]
    result = {}
    for dest, rel in SOURCES.items():
        shared = dest.parent == HELP
        if (helps if shared else root) != "1":
            continue
        if dest.name == ".p10k.zsh" and shells == "bash":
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
        if bundle:
            data = json.loads(Path(bundle).read_bytes())
            for path, name in TREES.items():
                if name == "fonts" and desktop != "1":
                    continue
                if name == "powerlevel10k" and shells == "bash":
                    continue
                result[str(path)] = data[name]
        for shell in ("bash", "zsh"):
            if shells in ("both", shell):
                result[str(ROOT / f".{shell}rc")] = encode(ENTRY, 0o600)
    return result


def directory(path, create=True):
    # Nunca seguir enlaces, incluso si solo un directorio intermedio es ajeno.
    for parent in reversed((path, *path.parents)):
        public = parent in (Path("/opt"), Path("/opt/dotfiles"), HELP)
        if create and not parent.exists():
            parent.mkdir(mode=0o755 if public else 0o700)
        info = parent.lstat()
        if not stat.S_ISDIR(info.st_mode) or info.st_uid or info.st_mode & 0o022:
            raise ValueError(f"Directorio de sistema inseguro: {parent}")
        if parent in (PRIVATE, BACKUPS) and info.st_mode & 0o077:
            raise ValueError(f"Directorio privado accesible a terceros: {parent}")


def valid_link(path, target):
    if path in TREES:
        prefix = PRIVATE / "releases" / TREES[path]
        return re.fullmatch(re.escape(str(prefix)) + "/[0-9a-f]{64}", target)
    return path in LINKS and target == str(LINKS[path])


def current(path, create=True):
    try:
        directory(path.parent, create)
        info = path.lstat()
    except FileNotFoundError:
        return None
    if stat.S_ISLNK(info.st_mode) and not info.st_uid and (path in LINKS or path in TREES):
        target = os.readlink(path)
        if valid_link(path, target):
            return {"link": target}
        raise ValueError(f"Enlace ajeno: {path} -> {target}")
    if not stat.S_ISREG(info.st_mode) or info.st_uid or info.st_nlink != 1:
        raise ValueError(f"Se conserva el archivo ajeno, especial o enlazado: {path}")
    return encode(path.read_bytes(), stat.S_IMODE(info.st_mode))


def replace(path, value):
    if value is None:
        path.unlink(missing_ok=True)
        return
    if isinstance(value, dict):
        if not valid_link(path, value["link"]):
            raise ValueError(f"Enlace inválido: {path}")
        with tempfile.TemporaryDirectory(dir=path.parent) as temp:
            link = Path(temp) / "new"
            link.symlink_to(value["link"])
            os.replace(link, path)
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


def prepare_tree(name, files, checking):
    required = {"nvim": "init.lua", "powerlevel10k": "powerlevel10k.zsh-theme"}
    if not isinstance(files, dict) or not files or (name in required and not files.get(required[name])):
        raise ValueError(f"Versión incompleta: {name}")
    for rel in files:
        p = Path(rel)
        if p.is_absolute() or not p.parts or ".." in p.parts or str(p) != rel:
            raise ValueError(f"Ruta de extra inválida: {rel}")
    digest = hashlib.sha256(json.dumps(files, sort_keys=True).encode()).hexdigest()
    target = PRIVATE / "releases" / name / digest
    if not checking:
        directory(target.parent)
        if not target.exists():
            with tempfile.TemporaryDirectory(dir=target.parent) as tmp:
                folder = Path(tmp) / "new"
                for rel, data in files.items():
                    dest = folder / rel
                    dest.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
                    replace(dest, [data, 0o600])
                folder.rename(target)
    for rel, data in files.items():
        if current(target / rel, create=False) != [data, 0o600]:
            raise ValueError(f"Falta o difiere: {target / rel}")
    return {"link": str(target)}


def plan(values, restoring=False, checking=False):
    allowed = set(SOURCES) | ENTRIES | set(TREES)
    if restoring:
        allowed.update(LINKS.values())
    if not values or not set(values) <= {str(p) for p in allowed}:
        raise ValueError("Inventario de sistema inválido")
    if restoring:
        return values
    copies, links = {}, {}
    for name, value in values.items():
        path = Path(name)
        if path in TREES:
            links[name] = prepare_tree(TREES[path], value, checking)
            continue
        mode = 0o644 if path.parent == HELP else 0o600
        if not value or value[1] != mode or not base64.b64decode(value[0], validate=True):
            raise ValueError(f"Contenido inválido: {name}")
        copies[str(LINKS.get(path, path))] = value
        if path in LINKS:
            links[name] = {"link": str(LINKS[path])}
    return {**copies, **links}


def check(values):
    failed = False
    for dest, data in values.items():
        try:
            for name, expected in plan({dest: data}, checking=True).items():
                if current(Path(name), create=False) == expected:
                    print(f"OK: {name}")
                else:
                    print(f"Pendiente: {name}")
                    failed = True
        except (ValueError, OSError) as error:
            print(f"Error: {error}")
            failed = True
    return int(failed)


def apply_changes(values, restoring=False):
    values = plan(values, restoring)
    before = {}
    for name, value in values.items():
        path = Path(name)
        if not restoring and path in TREES:
            directory(path.parent)
            if not path.is_symlink() and path.is_dir():
                print(f"Se conserva el directorio existente de root: {path}", file=sys.stderr)
                continue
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
    if args == ["check"]:
        try:
            sys.exit(check(json.load(sys.stdin)))
        except (ValueError, OSError) as error:
            sys.exit(f"Error: {error}")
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
