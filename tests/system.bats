setup() {
    cd "$BATS_TEST_DIRNAME/.."
    export DOTFILES_STAGE="$BATS_TEST_TMPDIR"
    export HOME="$DOTFILES_STAGE/home"
    mkdir -p "$HOME"
}

@test "el plan incluye herramientas y copias independientes sin escribir ni usar sudo" {
    run bash install.sh --profile server --bash-tools --help-files --root-config --dry-run
    [ "$status" -eq 0 ]
    [[ $output == *proc-mon.sh* && $output == */opt/help/createcert* ]]
    [[ $output == *'escritorio=0'* && $output == */opt/dotfiles/0* ]]
    [ ! -e "$DOTFILES_STAGE/opt" ]
    run bash install.sh --root-config --apply
    [ "$status" -ne 0 ]
    [ ! -e "$HOME/.bashrc" ]
}

@test "el plan prepara NvChad y Node antes de copiar módulos y enlazar" {
    run bash install.sh --profile cyber --packages --mode link --root-config --dry-run
    [ "$status" -eq 0 ]
    [[ $output == *NvChad*pnpm*profile.bash*".bashrc"*'Root: NvChad'* ]]
    run bash install.sh --root
    [ "$status" -ne 0 ]
    [[ $output == *'--root requiere'* ]]
    for action in --status --doctor; do
        run bash install.sh "$action" --root --help-files
        [ "$status" -ne 0 ]
        [[ $output == *'Operaciones de sistema bloqueadas en pruebas'* ]]
    done
}

@test "root comprueba enlaces y copias, detecta cambios y restaura sin privilegios" {
    python3 -I -B - <<'PY'
import json, os, sys
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0, "scripts")
import system as s
base = Path(os.environ["BATS_TEST_TMPDIR"])
s.PRIVATE = base / "private"
s.BACKUPS = base
rc, nvim = base / ".zshrc", base / "nvim"
copy = s.PRIVATE / "home/.zshrc"
s.ENTRIES = {rc}
s.LINKS = {rc: copy}
s.TREES = {nvim: "nvim"}
rc.write_bytes(b"original")
values = {str(rc): s.encode(s.ENTRY, 0o600),
          str(nvim): {"init.lua": s.encode(b"starter", 0o600)[0]}}
def directory(path, create=True):
    assert path == base or base in path.parents
    if create:
        path.mkdir(parents=True, exist_ok=True)
s.directory = directory
original = Path.lstat
def owned(path):
    info = list(original(path))
    info[4] = 0
    return os.stat_result(info)
with patch.object(Path, "lstat", owned):
    assert s.check(values) == 1 and not s.PRIVATE.exists()
    with patch.object(s.secrets, "token_hex", return_value="0123456789abcdef"):
        s.apply_changes(values)
    assert s.check(values) == 0
    assert rc.is_symlink() and rc.resolve() == copy
    assert nvim.is_symlink() and (nvim / "init.lua").read_bytes() == b"starter"
    copy.write_bytes(b"modified")
    assert s.check(values) == 1
    copy.write_bytes(s.ENTRY)
    s.apply_changes(json.loads((base / "0123456789abcdef").read_text()), restoring=True)
    assert not rc.is_symlink() and rc.read_bytes() == b"original"
    assert not nvim.is_symlink() and not copy.exists()
    rc.unlink()
    rc.symlink_to(base / "foreign")
    assert s.check(values) == 1 and os.readlink(rc) == str(base / "foreign")
PY
}

@test "restaurar el sistema es independiente y exige un identificador válido" {
    run bash install.sh --restore-system 0123456789abcdef --dry-run
    [ "$status" -eq 0 ]
    [[ $output == *0123456789abcdef* && $output != *full-upgrade* ]]
    run bash install.sh --restore-system ../../otro --apply
    [ "$status" -ne 0 ]
    run bash install.sh --restore-system 0123456789abcdef --root-config
    [ "$status" -ne 0 ]
}

@test "bash-tools prepara solo las utilidades elegidas y no ejecuta las descargas" {
    python3 -I -B - <<'PY'
import os, sys
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0, "scripts")
import extras
base = Path(os.environ["BATS_TEST_TMPDIR"])
with patch.object(extras, "api", return_value={"sha": "a" * 40}):
    specs = extras.resolve_tools()
assert set(specs) == {"colors.sh", "docker-purge.sh", "proc-mon.sh"}
assert all("a" * 40 in url for _, url, _ in specs.values())
with patch.object(extras, "get", return_value=b'#!/bin/sh\ntouch "$HOME/ran"\n'):
    release = extras.stage(base / "releases", specs)
    assert release == extras.stage(base / "releases", specs)
assert all(os.access(release / "bin" / name, os.X_OK) for name in specs)
assert not (Path.home() / "ran").exists()
PY
}

@test "el inventario de root respeta shell y escritorio sin copiar datos del usuario" {
    python3 -I -B - <<'PY'
import sys
sys.path.insert(0, "scripts")
import system as s
files = s.collect("0", "1", "bash", "0")
assert str(s.ROOT / ".bashrc") in files
assert str(s.ROOT / ".zshrc") not in files
assert not any("kitty" in path or "/opt/help/" in path for path in files)
assert all(mode == 0o600 for _, mode in files.values())
help_files = s.collect("1", "0", "both", "1")
assert set(help_files) == {"/opt/help/createcert", "/opt/help/pscredential"}
assert all(mode == 0o644 for _, mode in help_files.values())
PY
}

@test "el respaldo permite revertir un fallo intermedio y recuperar archivos ausentes" {
    python3 -I -B - <<'PY'
import json, os, sys
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0, "scripts")
import system as s
base = Path(os.environ["BATS_TEST_TMPDIR"])
a, b = base / "a", base / "b"
a.write_bytes(b"original")
s.SOURCES = {a: "a", b: "b"}
s.BACKUPS = base
s.current = lambda p: s.encode(p.read_bytes(), 0o600) if p.exists() else None
values = {str(p): s.encode(b"nuevo", 0o600) for p in (a, b)}
write = s.replace
def fail(path, value):
    if path == b:
        raise OSError("fallo simulado")
    write(path, value)
with patch.object(s, "replace", fail):
    try:
        s.apply_changes(values)
    except OSError:
        pass
    else:
        raise AssertionError("Se esperaba un error")
assert a.read_bytes() == b"original" and not b.exists()
with patch.object(s.secrets, "token_hex", return_value="0123456789abcdef"):
    s.apply_changes(values)
assert b.read_bytes() == b"nuevo"
s.apply_changes(json.loads((base / "0123456789abcdef").read_text()), restoring=True)
assert a.read_bytes() == b"original" and not b.exists()
PY
}
