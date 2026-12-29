# Errores y soluciones

Empieza desde la raíz de [dotfiles](README.md) con tu cuenta habitual. Si una terminal dejó de funcionar, conserva abierta otra sesión y ejecuta `bash --noprofile --norc` para revisar los archivos sin cargar los perfiles.

```bash
bash install.sh --status
bash install.sh --doctor
```

Ambos comandos son de consulta. Un archivo marcado como pendiente puede ser una personalización local. Revisa la diferencia antes de reemplazarlo. Si todavía no hay una instalación registrada, el diagnóstico usa la selección predeterminada.

| Síntoma | Revisa |
| --- | --- |
| El instalador rechaza el propietario de un directorio | [Permisos de /opt](#permisos-de-opt) |
| Fallan bash-tools, las ayudas o la copia para root | [Ayudas compartidas y perfil de root](#ayudas-compartidas-y-perfil-de-root) |
| El gestor falla o faltan paquetes | [Actualización y paquetes](#actualización-y-paquetes) |
| La instalación se interrumpió o quieres deshacerla | [Bloqueos y recuperación](#bloqueos-y-recuperación) |
| Faltan funciones, alias o comandos | [Shell y PATH](#shell-y-path) |
| Node funciona pero falta pnpm | [Node y pnpm con fnm](#node-y-pnpm-con-fnm) |
| El prompt, los iconos o Kitty se ven mal | [Prompt y fuentes](#prompt-y-fuentes) |
| Fallan las descargas o Neovim conserva otra configuración | [Extras y versiones](#extras-y-versiones) |
| El editor, navegador, grupo o shell no cambió | [Preferencias del sistema](#preferencias-del-sistema) |
| Fallan el portapapeles, las carpetas compartidas o la resolución | [VirtualBox y VMware](#virtualbox-y-vmware) |
| La hora está desfasada | [Fecha y hora](#fecha-y-hora) |
| El navegador busca el dominio o rechaza HTTPS | [Dominios y certificados](#dominios-y-certificados) |

## Permisos de /opt

Las instrucciones antiguas cambiaban el propietario de `/opt`. El instalador actual requiere que `/opt` y `/opt/dotfiles` pertenezcan a root, sin escritura para el grupo ni para otros usuarios. El subdirectorio de tu UID debe pertenecerte.

```bash
id
ls -ld /opt /opt/dotfiles "/opt/dotfiles/$UID"
```

Que falten los directorios de dotfiles antes de instalar es normal. Si **solo tú cambiaste el propietario de /opt siguiendo la guía antigua**, comprueba primero que sea un directorio real y que otras aplicaciones no dependan de esos permisos. En Kali o Debian puedes corregir únicamente el directorio superior.

```bash
sudo chown root:root /opt
sudo chmod 755 /opt
```

No uses opciones recursivas. Si el instalador indica un enlace inesperado, examina su destino con `readlink` antes de cambiar nada. En una máquina compartida consulta al administrador.

### Ayudas compartidas y perfil de root

Ejecuta `bash install.sh --status --root --help-files` desde la cuenta normal. Si falta `starter.json` en una versión antigua, revisa `bash install.sh --update --extras --root-config --dry-run`. Al aplicar se actualiza también el sistema. Si se conserva un directorio propio de Neovim, el diagnóstico indicará que falta el enlace administrado. Respalda esa configuración y apártala solo si deseas sustituirla por Starter.

Si el instalador indica que conserva una ruta enlazada o ajena, revisa el propietario y el destino que muestra el error. Una instalación antigua puede tener enlaces desde root hacia una cuenta personal. No edites esos destinos como root. Conserva una copia antes de retirar cualquier enlace y comprueba que los directorios pertenezcan a la cuenta adecuada.

Si necesitas deshacer cambios, conserva abierta la sesión administrativa y consulta los identificadores con `sudo ls -lt /opt/dotfiles/0/backups/`. Usa el ID de la operación que quieres deshacer en [la restauración del sistema](README.md#restaurar-archivos-del-sistema). El respaldo contiene solo los archivos modificados en esa operación. La restauración crea otro respaldo si hay cambios.

Si faltan las utilidades, abre una terminal nueva y consulta `type -a colors.sh docker-purge.sh proc-mon.sh`. Revisa el [plan de bash-tools](README.md#utilidades-y-configuración-de-root). Elige `--bash-tools` o `--no-extras` según quieras descargar u omitir las utilidades. Combinarlos produce un error.

Si `create_cert` o `ps_credential` indican que falta un archivo, comprueba `ls -l /opt/help/createcert /opt/help/pscredential`. Instalar los extras completos no activa las ayudas compartidas. Para añadirlas a una instalación existente revisa `bash install.sh --update --help-files --dry-run` y sustituye `--dry-run` por `--apply` cuando estés conforme.

## Actualización y paquetes

**Aparece `¿Continuar? [S/n]`.** Comprueba qué comando ejecutaste. El [actualizador independiente](README.md#actualización-del-sistema) conserva esa pregunta con `--apply` y la omite con `--apply -y`. El instalador actualizado ya incluye la confirmación automática en Linux. Si una ejecución anterior está esperando, el cambio de código no afecta a ese proceso. Revisa su resumen antes de responder. La solicitud de contraseña de `sudo` es independiente.

**La instalación se detiene antes de copiar archivos.** Revisa el primer error de la terminal. La actualización previa sucede antes de abrir el registro de dotfiles. En Kali o Debian comprueba conectividad, espacio y estado de los paquetes.

```bash
df -h / /var
dpkg --audit
apt-cache policy bat lsd starship
```

- Si otro proceso está usando APT o dpkg, espera a que termine. No borres sus archivos de bloqueo.
- Si fallan los índices, revisa la red, la fecha y las fuentes configuradas. No desactives la comprobación de firmas.
- Si ves `Sin candidato en APT`, el instalador omite ese nombre. Comprueba el campo de candidato en `apt-cache policy`. Para Starship y fzf también existen [extras independientes](README.md#herramientas-externas-y-versiones).
- Si elegiste un perfil pero no pediste paquetes, revisa el plan con `bash install.sh --update --packages --dry-run` después de la primera instalación.

Si falta un paquete fuera de APT, consulta el nombre en el catálogo de tu distribución. En Fedora usa `dnf info bat` o `yum info bat` si falta DNF. En Arch usa `pacman -Si bat`. En macOS distingue las fórmulas (`brew info --formula bat`) de las aplicaciones (`brew info --cask kitty`). Sustituye el ejemplo por el nombre que aparezca en el error. Si no necesitas aplicaciones gráficas en macOS, selecciona `server`.

Para instalar manualmente paquetes de esta guía en Kali o Debian, actualiza antes los índices y el sistema con `sudo apt update` y `sudo apt full-upgrade`. Revisa la transacción y reinicia cuando corresponda.

## Bloqueos y recuperación

Los [respaldos personales](README.md#respaldos-y-mantenimiento) pertenecen a la cuenta que ejecutó el instalador. Para las ayudas compartidas y root usa [la restauración del sistema](README.md#restaurar-archivos-del-sistema). Para tu cuenta, comprueba qué versión quieres recuperar.

```bash
state="$HOME/.local/state/dotfiles"
ls -lt "$state/backups"
cat "$state/latest"
tail -n 40 "$state/errors.log"
```

El registro puede estar vacío o no existir si el proceso falló al inicio. Si aparece **Hay otra operación o un bloqueo anterior**, confirma que ningún instalador siga activo. Solo entonces usa `rmdir "$state/lock"` para retirar el bloqueo vacío.

Para restaurar el último respaldo completo, revisa primero la primera línea. Ejecuta la segunda solo si el plan corresponde a los archivos que quieres recuperar.

```bash
bash install.sh --restore --dry-run
bash install.sh --restore --apply
```

Para elegir otro respaldo, coloca el nombre de su carpeta justo después de `--restore` en ambos comandos. La restauración genera un nuevo respaldo. Si aparece `El respaldo no cubre`, busca uno que incluya la selección actual antes de considerar la desinstalación.

Los respaldos de enlaces conservan el destino, no una copia de sus datos. Mantén el repositorio y las versiones de `/opt/dotfiles/$UID/releases/`. Los paquetes, las alternativas del sistema, los grupos y la shell de inicio se administran aparte.

## Shell y PATH

**Faltan dotfiles, dotprompt o los alias.** Comprueba la cuenta, las rutas de carga y el orden de búsqueda.

```bash
printf '%s\n' "$HOME" "$UID"
ls -l "/opt/dotfiles/$UID/init.sh" "/opt/dotfiles/$UID"/profile.*
printf '%s\n' "$PATH" | tr ':' '\n'
type -a dotfiles dotprompt fzf
```

- Si solo copiaste `.bashrc` o `.zshrc`, faltan los módulos de [la instalación actual](README.md#archivos-y-preferencias). Abre una terminal nueva tras instalar el perfil correcto.
- Si moviste el repositorio, ejecuta `bash install.sh --doctor` desde su nueva ubicación. Comprueba la ruta guardada en `~/.local/state/dotfiles/repository` y los enlaces personales antes de volver a instalar.
- Si aparece `^M` o `$'\\r'`, revisa `git ls-files --eol`. Los scripts deben mostrar `w/lf`. Guarda solo los archivos afectados en UTF-8 sin BOM y con finales LF.
- Si falla `wifi_connect`, comprueba `command -v nmcli` y `nmcli device status`. Pasa el nombre de la red entre comillas. La contraseña se solicita de forma interactiva.

### bat o lsd no aparecen

```bash
command -v bat || command -v batcat
command -v lsd
type -a cat ls
```

Los [alias](opt/dotfiles/aliases.sh) buscan primero `bat` y después `batcat`. Si solo existe el segundo, puedes invocarlo por ese nombre. Comprueba que `ENABLE_ALIASES` no esté en `false` en `~/.config/dotfiles/settings.conf`. Usa `command cat` y `command ls` para omitir temporalmente los alias.

### Node y pnpm con fnm

Abre una terminal nueva y comprueba qué versión de Node está activa y de dónde salen los comandos.

```bash
type -a fnm node npm pnpm
fnm current
node --version
npm --version
npm prefix -g
pnpm --version
```

Si falta fnm, revisa si usaste `--no-extras` o desactivaste su inicialización con `ENABLE_FNM=false` en `~/.config/dotfiles/settings.conf`. Si cambiaste de versión de Node, prueba `fnm use default` y vuelve a comprobar pnpm. Cada versión tiene sus propios paquetes globales.

Si el instalador indica que falta npm en la LTS, verifica la descarga de Node y revisa el plan con `bash install.sh --update --packages --dry-run`. Cuando hayas corregido la causa, repite con `--apply` en lugar de `--dry-run`. Evita `sudo npm` para las versiones de fnm.

## Prompt y fuentes

1. Prueba `dotprompt classic`. Si abre otra shell, vuelve con `exit`. Si falla también el selector, revisa [Shell y PATH](#shell-y-path).
2. Para Starship usa `command -v starship`. Para Powerlevel10k comprueba el archivo `powerlevel10k.zsh-theme` en `/opt/dotfiles/$UID/current/powerlevel10k/` o `~/powerlevel10k/`.
3. Si no se respeta tu elección, revisa `bash.prompt` o `zsh.prompt` en `~/.config/dotfiles/`. Una preferencia guardada con `--save` tiene prioridad sobre `settings.conf`.
4. Si ves cuadros en lugar de iconos en Linux, ejecuta `fc-match "FiraCode Nerd Font Mono"` y verifica el nombre devuelto. Si la fuente ya está instalada, actualiza la caché con `fc-cache -f ~/.local/share/fonts` y vuelve a abrir la terminal.

**Zsh avisa que no se pudo cargar `zsh/mathfunc`.** Con Zsh seleccionado, tanto la instalación y actualización con `--apply` como `bash install.sh --doctor` prueban el módulo sin cargar el tema. Si falla en Kali o Debian, el diagnóstico consulta automáticamente las versiones de los paquetes y audita dpkg. En tu cuenta se omite solo el inicio instantáneo y Powerlevel10k puede volver a mostrar el error. Root conserva el prompt clásico si falla el módulo. Cada nueva sesión con Powerlevel10k vuelve a intentar cargarlo.

Ejecuta `zsh -f -c 'zmodload zsh/mathfunc && echo OK'` para ver el error sin cargar Powerlevel10k. Si aparece `GLIBC_2.44 not found` como en Kali, la biblioteca cargada no ofrece la versión que necesita el módulo. En Kali o Debian revisa `apt policy libc6 zsh zsh-common` y `dpkg --audit`. Si hay actualizaciones pendientes, ejecuta `sudo apt update` y después `sudo apt full-upgrade`. Revisa los cambios antes de confirmar. Repite la comprobación en una sesión nueva. Cuando devuelva `OK`, abre otra terminal para volver a usar el inicio instantáneo si existe la caché.

**Kitty se cierra al abrirlo.** La [configuración personal](kitty.md#comprobar-la-configuración) pide Zsh. Comprueba `command -v zsh` desde otra terminal. Si elegiste solo Bash, revisa la selección de shell y el archivo `~/.config/kitty/kitty.conf`. Conserva `color.ini` en el mismo directorio.

**Faltan iconos.** En `standard` la [fuente de Kitty](README.md#fuentes) requiere extras completos. En WSL y WSLg se omite el escritorio. Sigue la [guía de Windows Terminal](windows-terminal.md#dotfiles-y-tipografía) para seleccionar la fuente en Windows.

## Extras y versiones

- **Error de red o SHA-256.** Revisa la conexión y la fecha. Si falla la integridad, detén la descarga y revisa la publicación de origen. Para aplazar los extras, añade `--no-extras` al plan. Esto no evita la actualización del sistema.
- **Falta Python.** Comprueba `python3 --version` para los extras y `command -v python2.7` para el lanzador heredado de pip2. Tener el lanzador no instala el intérprete.
- **Neovim conserva su configuración.** El instalador respeta un `~/.config/nvim` propio. Comprueba `ls -ld ~/.config/nvim` y guarda tus cambios antes de decidir si quieres sustituirlo.
- **No sabes qué se descargó.** Consulta `/opt/dotfiles/$UID/current/versions.json` para los extras completos y `/opt/dotfiles/$UID/tools/versions.json` para bash-tools. Si solo instalaste fnm, puede que ninguno exista. Comprueba `fnm --version` y revisa [Node y pnpm](#node-y-pnpm-con-fnm).

## Preferencias del sistema

En Kali y Debian comprueba los valores actuales antes de repetir la [selección de preferencias](README.md#preferencias-del-sistema).

```bash
type -a vi vim
update-alternatives --display vi
update-alternatives --display x-www-browser
getent passwd "$(id -un)" | cut -d: -f7
id -nG
```

El alias de una shell puede tener prioridad sobre la alternativa de `vi`. Si la aplicación está en otra ruta o no está instalada, el instalador omite la selección. El navegador del escritorio puede requerir una elección adicional en sus ajustes.

Si la shell no aparece en `/etc/shells`, revisa la instalación del ejecutable. El instalador no crea grupos ausentes. Para comprobar una nueva membresía o shell de inicio, cierra la sesión completa y vuelve a entrar.

## VirtualBox y VMware

Comprueba el hipervisor con `systemd-detect-virt --vm` si está disponible. Instala las herramientas de integración dentro del invitado. Configura el portapapeles y las carpetas que quieras compartir desde el anfitrión.

### VirtualBox

1. Si el invitado ya incluye Guest Additions, comprueba su estado antes de mezclar métodos de instalación. Revisa la [guía de Oracle](https://docs.oracle.com/en/virtualization/virtualbox/7.1/user/guestadditions.html) para los requisitos del kernel.
2. Si usas la imagen oficial, insértala desde **Dispositivos → Insertar imagen de CD de las Guest Additions**. Si ya está montada, abre ese directorio. En caso contrario, con la unidad en `/dev/cdrom`, usa `sudo mount -o ro /dev/cdrom /mnt`.
3. Desde el directorio del CD ejecuta `sudo sh ./VBoxLinuxAdditions.run`. Revisa los errores antes de reiniciar el invitado.
4. Para carpetas compartidas, comprueba `getent group vboxsf`. Si el grupo existe y necesitas acceso, ejecuta `sudo adduser "$(id -un)" vboxsf` y vuelve a iniciar sesión.

### VMware

La instalación de [Open VM Tools](https://github.com/vmware/open-vm-tools) es manual y queda fuera de todos los perfiles. En un invitado Kali o Debian con escritorio, tras actualizar el sistema, utiliza `sudo apt install open-vm-tools open-vm-tools-desktop`. En un servidor sin escritorio basta con `open-vm-tools`. Reinicia el invitado y comprueba el ajuste de resolución.

### VirtualBox en modo oscuro

Este ajuste corresponde al **anfitrión Linux**. Si VirtualBox no sigue el tema del escritorio, comprueba la versión de Qt. Debian ofrece [adwaita-qt para Qt 5](https://packages.debian.org/trixie/adwaita-qt) y [adwaita-qt6 para Qt 6](https://packages.debian.org/trixie/adwaita-qt6). Con el estilo compatible instalado, prueba `QT_STYLE_OVERRIDE=adwaita-dark VirtualBox`.

Si la prueba funciona y existe el lanzador indicado, crea una copia personal.

```bash
mkdir -p ~/.local/share/applications
cp -i /usr/share/applications/virtualbox.desktop ~/.local/share/applications/virtualbox-dark.desktop
```

Edita la línea `Exec=` de la sección principal de la copia y conserva los argumentos originales. Si la línea usaba `VirtualBox %U`, el resultado será el siguiente.

```desktop
Exec=env QT_STYLE_OVERRIDE=adwaita-dark VirtualBox %U
```

## Fecha y hora

En sistemas con systemd, usa `timedatectl status` para distinguir una zona horaria incorrecta de un reloj sin sincronizar. Si hay un servicio de sincronización disponible, activa NTP con `sudo timedatectl set-ntp true` y vuelve a consultar el estado. En una VM o WSL comprueba también el reloj del anfitrión. Consulta el [manual de timedatectl](https://manpages.debian.org/trixie/systemd/timedatectl.1.en.html).

## Dominios y certificados

Si el navegador envía un nombre local al buscador, prueba la URL completa. Si no encuentra el servidor, ejecuta `getent hosts equipo.htb` en Linux con el nombre de tu laboratorio. Consulta la [guía de dominios locales para Firefox y Chromium](README.md#dominios-locales-y-tld-personalizados) para revisar la barra de direcciones y la resolución mediante `/etc/hosts`.

Si falla HTTPS durante una prueba, comprueba la fecha, el proxy activo y la autoridad que emitió el certificado. Revisa los pasos de [Burp Suite y ZAP](README.md#certificados-de-burp-suite-y-zap). Si la autoridad no coincide, detén la prueba y revisa la configuración antes de continuar.
