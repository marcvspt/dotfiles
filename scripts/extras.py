"""Resolve upstream versions and stage immutable releases. Never run downloaded code."""
import base64
import hashlib
import io
import json
import os
from pathlib import Path
import platform
import re
import shutil
import sys
import tarfile
import tempfile
from urllib.request import Request, urlopen
from zipfile import ZipFile


def get(url, digest=None):
    request = Request(url, headers={"User-Agent": "dotfiles-installer"})
    with urlopen(request, timeout=90) as response:
        if not response.geturl().startswith("https://"):
            raise ValueError("Redirección sin HTTPS")
        data = response.read()
    if digest and hashlib.sha256(data).hexdigest() != digest:
        raise ValueError("SHA-256 incorrecto: " + url)
    return data


def api(project, endpoint):
    return json.loads(get(f"https://api.github.com/repos/{project}/{endpoint}"))


def asset(project, pattern):
    release = api(project, "releases/latest")
    tag = release["tag_name"]
    name = pattern.format(version=tag.lstrip("v"))
    for item in release["assets"]:
        if item["name"] == name:
            digest = item.get("digest") or ""
            if not re.fullmatch("sha256:[0-9a-f]{64}", digest):
                raise ValueError("Falta SHA-256: " + name)
            return tag, item["browser_download_url"], digest[7:]
    raise ValueError("No se encontró " + name)


def pip_wheel():
    metadata = json.loads(get("https://pypi.org/pypi/pip/json"))
    choices = {}
    for version, entries in metadata["releases"].items():
        if not re.fullmatch(r"\d+(\.\d+)+", version):
            continue
        for item in entries:
            if not item.get("yanked") and item["filename"].endswith("-py2.py3-none-any.whl"):
                choices[tuple(map(int, version.split(".")))] = (
                    version, item["url"], item["digests"]["sha256"])
    return choices[max(choices)]


def source(project, stable=False):
    revision = (api(project, "releases/latest")["tag_name"] if stable
                else api(project, "commits/HEAD")["sha"])
    if not re.fullmatch(r"[\w.-]+", revision):
        raise ValueError("Revisión inválida")
    return revision, f"https://codeload.github.com/{project}/zip/{revision}", None


TOOLS = ("colors.sh", "docker-purge.sh", "proc-mon.sh")


def resolve_tools():
    project = "marcvspt/bash-tools"
    revision = api(project, "commits/HEAD")["sha"]
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        raise ValueError("Revisión de bash-tools inválida")
    return {name: (revision, f"https://raw.githubusercontent.com/{project}/{revision}/{name}", None)
            for name in TOOLS}


def resolve(zsh, desktop, developer, legacy, fnm_only=False):
    system = {"Linux": "linux", "Darwin": "darwin"}[platform.system()]
    arch = {"x86_64": "amd64", "aarch64": "arm64", "arm64": "arm64"}[platform.machine()]
    machine = "x86_64" if arch == "amd64" else "aarch64"
    binary = "macos" if system == "darwin" else ("linux" if arch == "amd64" else arch)
    if fnm_only:
        return {"fnm": asset("Schniz/fnm", f"fnm-{binary}.zip")}
    target = "unknown-linux-musl" if system == "linux" else "apple-darwin"
    specs = {
        "fzf": asset("junegunn/fzf", "fzf-{version}-" + system + "_" + arch + ".tar.gz"),
        "starship": asset("starship/starship", f"starship-{machine}-{target}.tar.gz"),
    }
    if developer:
        specs["fnm"] = asset("Schniz/fnm", f"fnm-{binary}.zip")
        specs["nvim"] = source("NvChad/starter")
    if desktop:
        specs["fonts"] = asset("ryanoasis/nerd-fonts", "FiraCode.zip")
    if zsh:
        specs["powerlevel10k"] = source("romkatv/powerlevel10k", stable=True)
        specs["plugins"] = source("ohmyzsh/ohmyzsh")
    if legacy:
        specs["pip2"] = pip_wheel()
    return specs


def put(path, data, executable=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    path.chmod(0o700 if executable else 0o600)


def unpack(root, name, data):
    if name in TOOLS:
        if not data or b"\0" in data:
            raise ValueError("Script inválido: " + name)
        put(root / "bin" / name, data, True)
        return
    if name in ("fzf", "starship"):
        with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
            member = next(m for m in archive if m.isfile() and Path(m.name).name == name)
            put(root / "bin" / name, archive.extractfile(member).read(), True)
        return
    with ZipFile(io.BytesIO(data)) as archive:
        for member in archive.infolist():
            path = Path(member.filename)
            if path.is_absolute() or ".." in path.parts:
                raise ValueError("Ruta inválida en ZIP")
            if member.is_dir():
                continue
            if name == "fnm":
                if path.name == "fnm":
                    put(root / "bin/fnm", archive.read(member), True)
                continue
            if name == "fonts" and path.suffix != ".ttf":
                continue
            if name in ("nvim", "powerlevel10k", "plugins"):
                path = Path(*path.parts[1:])
            if name == "plugins":
                if str(path) not in ("plugins/git/git.plugin.zsh", "plugins/sudo/sudo.plugin.zsh", "lib/git.zsh"):
                    continue
                path = Path(path.name)
            put(root / name / path, archive.read(member), bool(member.external_attr >> 16 & 0o111))
    if name == "pip2":
        put(root / "bin/pip2", b'#!/usr/bin/env bash\nset -eu\nbase=$(cd "$(dirname "$0")/.." && pwd -P)\nexport PYTHONPATH="$base/pip2"\nexec python2.7 -s -m pip "$@"\n', True)


def stage(directory, specs):
    manifest = json.dumps(specs, sort_keys=True, indent=2).encode()
    # Distinguir las versiones anteriores que carecen de la copia limpia.
    key = b"starter-v1\n" + manifest if "nvim" in specs else manifest
    release = directory / hashlib.sha256(key).hexdigest()[:24]
    if release.is_symlink() or directory.is_symlink():
        raise ValueError("No se permiten enlaces en la caché")
    if release.exists():
        if (release / "versions.json").read_bytes() != manifest:
            raise ValueError("Caché inconsistente")
        return release
    directory.mkdir(parents=True, exist_ok=True)
    required = {"fzf": "bin/fzf", "starship": "bin/starship", "fnm": "bin/fnm",
                "nvim": "nvim/init.lua", "powerlevel10k": "powerlevel10k/powerlevel10k.zsh-theme",
                "plugins": "plugins/git.plugin.zsh", "pip2": "pip2/pip/__main__.py"}
    with tempfile.TemporaryDirectory(dir=directory) as tmp:
        root = Path(tmp) / "release"
        for name, (version, url, digest) in specs.items():
            print(f"[#] {name} {version}", file=sys.stderr)
            unpack(root, name, get(url, digest))
            if name in required and not (root / required[name]).is_file():
                raise ValueError("Archivo incompleto: " + name)
        if "plugins" in specs:
            for item in ("git.zsh", "sudo.plugin.zsh"):
                if not (root / "plugins" / item).is_file():
                    raise ValueError("Falta " + item)
        if "fonts" in specs and not list((root / "fonts").rglob("*NerdFontMono*.ttf")):
            raise ValueError("Falta FiraCode Nerd Font Mono")
        if "nvim" in specs:
            # Capturar solo los archivos descargados antes de exponer nvim al usuario.
            bundle = {}
            for name in ("nvim", "fonts", "powerlevel10k"):
                if name in specs:
                    folder = root / name
                    bundle[name] = {
                        str(p.relative_to(folder)): base64.b64encode(p.read_bytes()).decode("ascii")
                        for p in sorted(folder.rglob("*")) if p.is_file()
                    }
            put(root / "starter.json", json.dumps(bundle).encode())
        put(root / "versions.json", manifest)
        root.rename(release)
    return release


if __name__ == "__main__":
    directory = Path(sys.argv[1])
    specs = resolve_tools() if sys.argv[2:] == ["--bash-tools"] else resolve(
        *(flag == "1" for flag in sys.argv[2:]))
    print(stage(directory, specs))
