# Contribuir a dotfiles

Consulta el [README](README.md) para conocer el entorno y la instalación. Si trabajas con un agente, sigue también [AGENTS.md](AGENTS.md).

## Preparar un cambio

1. Indica qué herramienta, distribución y tipo de sesión afecta el cambio. Describe el comportamiento actual y el esperado.
2. Revisa el archivo de origen, quién lo carga y su ruta de instalación. Mantén un objetivo por cambio y conserva el trabajo previo.
3. Documenta los requisitos y los cambios de uso en el README. Distingue los paquetes necesarios de las herramientas opcionales. Añade a [Errores.md](Errores.md) los problemas reproducibles con su solución y el entorno donde se comprobó.
4. Usa nombres en inglés para archivos nuevos y respeta los nombres exigidos por cada herramienta. Redacta la documentación y los commits en español. Reserva los emojis para unos pocos puntos del README, como el título o una advertencia. Conserva los encabezados enlazados y los mensajes de commit sin emojis.

Evita copiar perfiles completos desde tu equipo. Revisa el diff para excluir historiales, credenciales, claves privadas, rutas personales y datos sensibles en capturas o ejemplos.

## Verificación

La [integración continua](.github/workflows/checks.yml) usa ShellCheck, shfmt y [pruebas Bats](tests). En sesiones con IA, el propietario crea las ramas y ejecuta las pruebas e instalaciones, salvo autorización expresa para comprobaciones concretas. El agente trabaja en la rama actual y revisa los resultados.

| Cambio | Qué comprobar |
| --- | --- |
| Documentación | Revisa enlaces, anclas, mayúsculas y bloques de código. Contrasta las opciones con [install.sh](install.sh) y los destinos con [files.sh](scripts/files.sh). |
| Perfiles y paquetes | Compara los [catálogos](packages) con [la selección de paquetes](scripts/packages.sh) y [sus pruebas](tests/packages.bats). Comprueba los tres perfiles y las exclusiones de WSL. |
| Herramientas externas | Revisa [extras.py](scripts/extras.py), [node.sh](scripts/node.sh) y [las pruebas de fnm](tests/node.bats). Usa descargas y ejecutables simulados. |
| Ayudas y root | Revisa el inventario de [system.py](scripts/system.py) y las [pruebas de restauración](tests/system.bats). Mantén las pruebas aisladas de `/root` y `/opt` reales. |
| Preferencias del sistema | Comprueba la simulación, el rechazo de valores no permitidos y la conservación de membresías previas. Usa [sustitutos de los comandos privilegiados](tests/preferences.bats) en las pruebas. |
| Bash o Zsh | Sintaxis, inicio interactivo, alias y orden del `PATH`. Si la función es compartida, compruébala en ambas shells. |
| Prompt y terminales | Abre una terminal de prueba y revisa prompt, símbolos y tema. Contrasta los atajos con [Kitty](kitty.md) o [Windows Terminal](windows-terminal.md). |
| Vim, Nano, htop o Xdefaults | Comprueba en la aplicación correspondiente que se cargue el ajuste y que los atajos afectados funcionen. |
| Utilidades y ayudas | Revisa intérprete, permisos, rutas, privilegios y efectos sobre el sistema. Comprueba que las funciones muestren las ayudas como texto. |

Desde la raíz del repositorio, en Linux con el intérprete correspondiente, ejecuta solo las líneas aplicables para revisar la sintaxis sin cargar los perfiles ni aplicar actualizaciones.

```bash
(
  for file in install.sh scripts/*.sh opt/dotfiles/*.sh home/bashrc opt/dotfiles/profile.bash opt/bin/*.sh; do
    bash -n "$file" || exit 1
  done
  for file in home/zshrc home/p10k.zsh opt/dotfiles/profile.zsh opt/dotfiles/*.sh; do
    zsh -fn "$file" || exit 1
  done
)
```

Cada comando debe terminar con código cero y sin errores de sintaxis. La carga de complementos y el comportamiento interactivo requieren una sesión de prueba. Conserva una copia de los archivos que vayas a sustituir y usa una máquina desechable para probar cambios que afecten a paquetes, permisos o archivos de sistema.

Para cambios en el instalador, ejecuta desde la raíz como usuario normal en Debian o Ubuntu con Bash 4.4 o posterior, Python 3.8 o posterior, Zsh, Bats, ShellCheck y shfmt. Algunas pruebas de integración esperan un sistema APT. Los casos de selección de otros gestores usan datos simulados.

```bash
shellcheck -S error -s bash install.sh scripts/*.sh opt/dotfiles/*.sh opt/bin/*.sh
shfmt -ln bash -i 4 -l install.sh scripts/*.sh opt/dotfiles/*.sh opt/bin/*.sh
bats tests
bash install.sh --profile cyber --packages --dry-run
bash install.sh --profile standard --wsl --packages --dry-run
bash install.sh --profile server --bash-tools --help-files --root-config --dry-run
bash opt/bin/sys-update.sh --dry-run
```

ShellCheck debe terminar sin errores. shfmt enumera diferencias de estilo sin reescribir archivos. Bats debe finalizar sin fallos con un directorio personal temporal. La simulación debe limitarse a mostrar el plan. Comprueba la instalación real de paquetes por separado en una máquina desechable. Al agregar una distribución, revisa sus catálogos, la selección de gestor y los casos de prueba. Prioriza `apt` sobre `apt-get` y `dnf` sobre `yum` en Fedora.

Antes de entregar, revisa `git status --short`, `git diff` y `git diff --check`. Para cambios preparados, añade `--cached` a los dos comandos de diff. Revisa por separado el contenido de los archivos nuevos sin seguimiento.

## Mensajes de commit

Usa `Prefijo: descripción` o `Prefijo(área): descripción`. Empieza la descripción con un verbo concreto en español y omite el punto final. Conserva la capitalización de los prefijos.

| Prefijo | Uso |
| --- | --- |
| `Fix:` | Corregir un defecto. |
| `Feature:` | Añadir una función o capacidad. |
| `Refactor:` | Reorganizar sin alterar el comportamiento. |
| `Style:` | Ajustar el formato del código. |
| `UI:` | Cambiar la apariencia del terminal o del prompt. |
| `Docs:` | Actualizar documentación. |
| `Test:` | Añadir comprobaciones. |
| `Perf:` | Mejorar el rendimiento. |
| `Build:` | Cambiar dependencias o compilación. |
| `CI:` | Modificar la integración continua. |
| `Chore:` | Realizar otras tareas de mantenimiento. |
| `Revert:` | Revertir un cambio previo. |

```text
Fix(zsh): evita duplicados en el PATH
UI(kitty): ajusta el contraste de la selección
Docs: aclara cómo cambiar el prompt de Bash
```

## Entrega

Explica qué cambió y por qué. Indica qué comprobaste, en qué entorno y qué queda pendiente. Si el cambio requiere pasos manuales, incluye cómo aplicarlo y cómo recuperar la configuración anterior.
