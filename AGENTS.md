# Instrucciones para agentes de dotfiles

Lee [README.md](README.md) y [CONTRIBUTING.md](CONTRIBUTING.md) antes de editar. Consulta [Errores.md](Errores.md) cuando el cambio afecte a un problema conocido.

## Contexto y rutas

Este repositorio prioriza Kali Linux y Debian. Arch Linux, Fedora y macOS con Homebrew tienen soporte experimental. Comprueba la [selección de perfiles](README.md#perfiles-comunes) y el [filtro de WSL y WSLg](README.md#wsl-y-wslg) antes de generalizar un cambio.

| Origen | Destino | Relación que debes revisar |
| --- | --- | --- |
| `home/` | Directorio personal | El punto inicial se añade al instalar. Por ejemplo, [home/zshrc](home/zshrc) se copia a `~/.zshrc`. |
| `config/` | `~/.config/` | Conserva las subcarpetas. [kitty.conf](config/kitty/kitty.conf) incluye [color.ini](config/kitty/color.ini). |
| `opt/bin/` | `/opt/dotfiles/$UID/bin/` | Actualizador privado en el PATH de ambas shells. |
| [Módulos de terminal](opt/dotfiles) | `/opt/dotfiles/$UID/` | Las entradas personales cargan `profile.bash` o `profile.zsh`. Ambas usan `init.sh`. |
| [Perfil de root](opt/dotfiles/root.sh) | `/opt/dotfiles/0/` | `--root-config` enlaza copias privadas en `home/` y versiones en `releases/`. Usa `--status --root` o `--doctor --root` para comprobarlas sin escribir. |
| `opt/help/` | `/opt/help/` | `--help-files` copia las ayudas seleccionadas como texto. Revisa el inventario de [system.py](scripts/system.py). |

El instalador [install.sh](install.sh) gestiona archivos personales con [scripts/files.sh](scripts/files.sh). Revisa el inventario, la selección de perfil y la recuperación al modificar rutas. Conserva la simulación por defecto, la confirmación explícita y los respaldos antes de sustituir archivos. El código personalizado se instala en `/opt/dotfiles/$UID/` con permisos privados. En el directorio personal solo deben quedar entradas de inicio, preferencias, archivos de aplicación y datos de usuario.

Las utilidades de bash-tools tienen su propio enlace privado `tools`. Conserva la lista explícita de archivos en [extras.py](scripts/extras.py). Las opciones `--root-config` y `--help-files` se solicitan por separado al instalar o actualizar. Mantén la [restauración del sistema](README.md#restaurar-archivos-del-sistema) separada de la [recuperación personal](README.md#respaldos-y-mantenimiento). Revisa [system.sh](scripts/system.sh) y sus [pruebas sin privilegios](tests/system.bats). Root solo carga copias propias, nunca módulos ni enlaces de un usuario normal.

Completa las descargas y la preparación de Node antes de sustituir configuraciones. Conserva en `starter.json` la selección original de NvChad, Powerlevel10k y fuentes antes de activar los enlaces personales. Root recibe copias independientes al final. Mantén el diagnóstico sin creación de directorios ni respaldos.

Los catálogos viven en [packages](packages) y se seleccionan en [scripts/packages.sh](scripts/packages.sh). Prioriza siempre `apt` sobre `apt-get` y `dnf` sobre `yum` en Fedora. Usa la segunda opción solo si falta la primera. No agregues operaciones de paquetes a la inicialización de una shell.

En todas las familias, `server.txt` es la base común y `standard.txt` añade el escritorio. El perfil `cyber` añade `cyber.txt` y los extras gráficos de `ui.txt`. WSL omite ambas listas gráficas en Linux. En macOS esas listas contienen exclusivamente casks de Homebrew. Mantén Node.js y npm fuera de todos los catálogos. [node.sh](scripts/node.sh) usa la LTS de fnm para instalar pnpm sin privilegios durante la instalación o actualización.

## Antes de editar

Prioriza Kali y Debian. Mantén la actualización del sistema antes de instalar paquetes o configuraciones y el aviso de reinicio sin reiniciar automáticamente. Las simulaciones, el diagnóstico y la recuperación deben seguir disponibles sin actualizar. Para las aplicaciones de escritorio de terceros, mantén enlaces por plataforma en el README. No agregues sus repositorios. Los extras independientes resuelven la versión actual al instalar o actualizar.

[sys-update.sh](opt/bin/sys-update.sh) comparte la detección de sistema, la elección de gestor y la paleta ANSI con el instalador. Conserva su funcionamiento autónomo, sin efectos al importarlo. Respeta `NO_COLOR`, las redirecciones y la simulación por defecto. Distingue la actualización del sistema de la actualización de dotfiles.

En Linux, el instalador acepta las confirmaciones de paquetes al aplicar. El actualizador independiente mantiene las preguntas del gestor salvo con `-y` o `--yes`. Estas opciones por sí solas nunca activan `--apply`. Revisa ambos modos en [las pruebas del actualizador](tests/update.bats).

- Trabaja en la rama actual. El propietario crea las ramas nuevas. Revisa el estado de Git y conserva los cambios previos.
- Identifica qué archivos cargan la configuración y cómo se instala. Si el README difiere del código, señala la discrepancia y evita cambiar el comportamiento por suposición.
- Limita la edición al objetivo solicitado. Conserva el formato, los finales de línea de Linux y los permisos de ejecución existentes.

## Configuraciones y scripts

- Las [preferencias del sistema](scripts/preferences.sh) son opcionales. Exige una selección explícita para cambiar alternativas, grupos o shell de inicio. No repitas esos cambios al actualizar o restaurar. Usa comandos simulados para probar operaciones privilegiadas.
- En el README usa pocos emojis y conserva las anclas enlazadas. Mantén los pasos de instalación en el README y explica en [Errores.md](Errores.md) cómo reconocer, diagnosticar y resolver cada problema. Revisa [Kitty](kitty.md) y [Windows Terminal](windows-terminal.md) cuando cambien atajos, fuentes o perfiles de escritorio.
- Compara [home/bashrc](home/bashrc) y [home/zshrc](home/zshrc) al modificar alias, funciones o el orden del `PATH`. Respeta las diferencias de sintaxis e inicialización.
- Mantén los módulos de [opt/dotfiles](opt/dotfiles) compatibles con Bash y Zsh. Conserva tanto Starship como los estilos clásicos de Bash y Powerlevel10k en Zsh. El selector `dotprompt` permite probar un tema en una shell hija y guardar la preferencia por separado. Las preferencias locales son datos y se excluyen de Git.
- Revisa qué ocurre si falta una herramienta opcional. Conserva las alternativas existentes, como `bat`, `batcat` y `cat` para las ayudas.
- Al cambiar dependencias, revisa las listas de instalación por distribución y las variantes para WSL. Consulta fuentes oficiales si la compatibilidad depende de la versión.
- No agregues al inicio de la shell instalaciones, actualizaciones del sistema ni operaciones que requieran privilegios.

## Responsabilidades y entrega

El agente puede inspeccionar el repositorio, editar archivos y comprobar enlaces, referencias y diferencias. El propietario ejecuta los comandos del proyecto, incluidas las pruebas de shell, la instalación y las actualizaciones. No cargues perfiles, ejecutes scripts de mantenimiento ni copies archivos al sistema para verificarlos.

Aplica la [guía de contribución](CONTRIBUTING.md). Cuando haga falta una prueba, indica al propietario el directorio, el comando exacto, su propósito y el resultado esperado. Distingue la revisión estática de las pruebas realizadas y señala lo pendiente.

Actualiza el README si cambia la instalación o el uso y este archivo si cambia la estructura o el flujo de trabajo. Incluye una sugerencia de commit en la entrega. No hagas commits ni publiques cambios sin autorización.
