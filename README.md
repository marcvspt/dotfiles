# Dotfiles

Entorno de terminal para Kali Linux y Debian, con perfiles para desarrollo, escritorio, administración y análisis defensivo. El instalador distingue WSL y permite combinar componentes.

- [Inicio rápido](#inicio-rápido)
- [Perfiles y distribuciones](#perfiles-y-distribuciones)
- [Respaldos y mantenimiento](#respaldos-y-mantenimiento)
- [Actualización del sistema](#actualización-del-sistema)
- [Instalaciones manuales](#instalaciones)
- [Configuraciones](#configuraciones)
- [Cambiar prompt](#cambiar-prompt)
- [Errores y soluciones](Errores.md)
- [Contribuciones](CONTRIBUTING.md) e [historial](CHANGELOG.md)

## Inicio rápido

Usa Bash 4.4 o posterior desde la raíz del repositorio con tu cuenta habitual. Revisa primero la simulación.

**Antes de instalar o actualizar configuraciones**, incluso sin `--packages`, el instalador actualiza el sistema. En Kali y Debian ejecuta `sudo apt update` y `sudo apt full-upgrade`. Si falta apt, usa apt-get con dist-upgrade. Revisa las posibles eliminaciones antes de aceptar la transacción. Si falla, la instalación se detiene.

Se recomienda **reiniciar la máquina** después de actualizar. En WSL reinicia la distribución. El instalador muestra el aviso y continúa, sin reiniciar automáticamente. Los respaldos de dotfiles solo cubren archivos del entorno.

Fedora utiliza dnf o yum y Arch ejecuta `pacman -Syu`. En macOS, [actualiza primero el sistema](https://support.apple.com/en-us/108382) y confirma ese paso con `--system-updated`. El instalador actualizará Homebrew. En distribuciones sin gestor reconocido también se requiere confirmar la actualización manual. Esta opción no omite la actualización automática de Linux cuando hay un gestor compatible.

La simulación, el diagnóstico, el estado, los respaldos, la restauración y la desinstalación no actualizan el sistema.

```bash
bash install.sh --profile developer --shell both --dry-run
bash install.sh --profile developer --shell both --apply
```

Sin argumentos, en una terminal, `bash install.sh` pregunta por el perfil, la shell, el prompt y los paquetes. La respuesta predeterminada deja el sistema intacto. Con argumentos, los cambios requieren `--apply`.

- `--shell bash|zsh|both` elige los perfiles de inicio. Por defecto se incluyen ambos. Solo `--login-shell bash` o `--login-shell zsh` cambia la shell de inicio de tu cuenta con `chsh`. Este cambio queda fuera del respaldo.
- `--mode copy` copia archivos. Con `--mode link` los cambios en el repositorio se reflejan directamente en tu cuenta. Conserva el repositorio en una ruta estable y de confianza.
- `--prompt classic|starship` funciona con ambas shells. También puedes elegir `arch` o `generic` para Bash y `p10k` para Zsh al seleccionar una sola shell.
- `--packages` instala los paquetes del perfil después de la actualización general del sistema. El gestor conserva sus confirmaciones.
- `--extras` busca las versiones externas más recientes. Se activa en `full --packages` y al actualizar una instalación que ya tiene extras. Usa `--no-extras` para omitir la descarga.
- `--pip2` incluye el último wheel de pip compatible con Python 2.7. Implica `--extras` y requiere un intérprete `python2.7` para funcionar.
- `--help` muestra las opciones. La primera instalación puede solicitar `sudo` para crear el directorio privado en `/opt`.

## Perfiles y distribuciones

Todos los perfiles incluyen los archivos comunes, editores, htop y la configuración de Starship. La selección de paquetes está en [packages](packages). Los perfiles son acumulativos al instalar sobre una selección anterior. Para retirar componentes, desinstala y vuelve a elegir.

| Perfil | Selección adicional |
| --- | --- |
| `minimal` | Bash, bat, lsd, Neovim, fzf, Starship, ranger, búsqueda y compresión de archivos. |
| `desktop` | Kitty, aplicaciones gráficas y LibreOffice. WSL omite el grupo. |
| `developer` | Compiladores, gettext, jq, HTTPie y lenguajes. En APT incluye Docker fuera de WSL. |
| `cybersecurity` | OpenSSL, GnuPG y ShellCheck. Kali incluye también utilidades de análisis de tráfico. |
| `server` | tmux, rsync, DNS y herramientas de red. |
| `full` | Combina los grupos anteriores. En Kali con escritorio añade Chromium, Tor Browser Launcher y Wireshark. |
| `custom` | Grupos separados por comas, por ejemplo `--profile custom --components developer,server`. |

| Detección | Gestor preferido | Alternativa si falta |
| --- | --- | --- |
| Debian, Kali, Ubuntu, Linux Mint y Parrot | `apt` | `apt-get` |
| Fedora | `dnf` | `yum` |
| Arch Linux | `pacman` | — |
| macOS con Bash moderno | `brew` | — |

Para otras distribuciones se consulta `ID_LIKE` y se intenta identificar la familia Debian, Fedora o Arch. El instalador solo cambia de gestor si el preferido está ausente. Los sistemas sin catálogo admiten gestionar archivos sin paquetes. La compatibilidad fuera de Kali y Debian es experimental. Falta validar los catálogos en instalaciones limpias. El diagnóstico distingue WSL, WSLg y las máquinas virtuales detectables por systemd. En VMware el perfil completo de APT añade Open VM Tools.

### Instalación completa con paquetes

Para recuperar el entorno de terminal original, revisa el plan de tu distribución y aplica la misma selección desde la raíz del repositorio.

```bash
bash install.sh --profile full --shell both --packages --dry-run
bash install.sh --profile full --shell both --packages --apply
```

Los catálogos de [APT](packages/apt) incluyen las utilidades originales de Debian y los extras de LibreOffice en español. Con `--shell zsh` o `--shell both` también se instalan Zsh, sugerencias y resaltado de sintaxis. En WSL, `full` conserva `xclip`, `xterm` y `suckless-tools` de las listas originales y excluye el escritorio y Docker.

La simulación muestra los nombres solicitados. Tras actualizar APT, el instalador consulta los candidatos con `apt-cache policy` y avisa de cada paquete omitido. Los programas con instaladores externos de escritorio figuran en [aplicaciones manuales](#aplicaciones-de-instalación-manual). Las herramientas de explotación y reconocimiento ofensivo de las listas históricas quedan fuera de la automatización.

## Respaldos y mantenimiento

```bash
bash install.sh --status
bash install.sh --doctor
bash install.sh --backup --apply
bash install.sh --update --dry-run
bash install.sh --restore --dry-run
bash install.sh --uninstall --dry-run
```

En una terminal nueva también puedes usar `dotfiles doctor`, `dotfiles status` o `dotfiles update --apply` si conservas el repositorio en la misma ubicación. El diagnóstico informa de herramientas ausentes. El estado devuelve 1 si detecta diferencias en los archivos seleccionados.

- `--update` vuelve a aplicar la selección desde la copia local. Actualiza el repositorio por separado.
- `--backup` guarda una copia manual. Cada operación que cambia los archivos personales crea un respaldo en `~/.local/state/dotfiles/backups/`. Los enlaces se guardan como enlaces. Los errores durante la escritura se registran en `~/.local/state/dotfiles/errors.log`.
- `--restore` usa el último respaldo completo. Para elegir uno anterior, pasa el nombre de su carpeta como ID. Revisa la simulación y repite con `--apply`. La restauración también genera un respaldo.
- `--uninstall` recupera los originales y retira los archivos que creó el instalador. Se conservan los paquetes, los respaldos, las preferencias personales creadas aparte y los directorios. Las operaciones de paquetes se realizan por separado y carecen de reversión automática.
- Si una operación se interrumpe, revisa el último respaldo y el registro. Antes de retirar un bloqueo en `~/.local/state/dotfiles/lock`, confirma que el instalador terminó.

## Actualización del sistema

[sys-update.sh](opt/bin/sys-update.sh) funciona de forma independiente. Detecta la distribución y comparte la selección del gestor con el instalador. En WSL actúa dentro de la distribución Linux. En macOS solo gestiona los paquetes de Homebrew.

```bash
bash opt/bin/sys-update.sh --dry-run
```

Sin argumentos también muestra el plan. Tras revisarlo, usa `sudo bash opt/bin/sys-update.sh --apply` en Linux o `bash opt/bin/sys-update.sh --apply` en macOS. La copia instalada se encuentra en `/opt/dotfiles/$UID/bin/sys-update.sh`. El actualizador independiente incluye tareas de limpieza. `dotfiles update --apply` actualiza primero el sistema y luego vuelve a aplicar los archivos y extras seleccionados.

| Gestor | Operaciones previstas |
| --- | --- |
| apt o apt-get | Actualizar índices, configurar paquetes pendientes, reparar dependencias, actualizar y limpiar. La alternativa usa [dist-upgrade](https://manpages.debian.org/unstable/apt/apt-get.8.en.html). |
| [dnf](https://dnf.readthedocs.io/en/latest/command_ref.html) | Renovar metadatos, actualizar, retirar dependencias sin uso y limpiar paquetes en caché. |
| [yum](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/7/html/system_administrators_guide/ch-yum) | Actualizar y limpiar paquetes en caché. |
| [pacman](https://man.archlinux.org/man/pacman.8.en) | Sincronizar y actualizar con `-Syu`, luego limpiar la caché con `-Sc`. |
| [Homebrew](https://docs.brew.sh/Manpage) | Actualizar índices y paquetes, retirar dependencias sin uso y limpiar versiones anteriores. |

En Linux se ejecuta `updatedb` al final si existe. La simulación enumera comandos, sin resolver transacciones. Al aplicar, algunos pasos pueden retirar paquetes o versiones almacenadas. Los respaldos de dotfiles no revierten esas operaciones.

Ambos scripts usan la paleta de [bash-tools](https://github.com/marcvspt/bash-tools/blob/master/colors.sh). Para ocultar los colores usa `NO_COLOR=1 bash install.sh --doctor`. La salida redirigida conserva los símbolos en texto plano.

## Instalaciones

### Software del sistema

Algunas ya están instaladas cuando se descarga e importada una máquina preconfigurada, sin embargo, instalando desde 0 con las `.iso` no siempre, dependerá de que software se seleccione en el instalador. Recuerda ejecutar antes:


```bash
sudo apt update
sudo apt full-upgrade
```

Se recomienda reiniciar la máquina antes de continuar con la instalación manual.

#### Kali


```bash
sudo apt install -y alsa-utils bat chromium cmake command-not-found curl dnsutils docker-compose docker.io ffuf flameshot fzf gcc gettext gettext-base gettext-doc gettext-el git gobuster gzip html2text htop httpie imagemagick iptables jq kitty lsd macchanger make moreutils nano ncat neovim netdiscover netmask net-tools nmap openssl openvpn p7zip p7zip-full plocate proxychains python2 python3 python3-pip python-is-python3 ranger rlwrap starship suckless-tools tcpdump tor torbrowser-launcher tree ufw unzip vim wget whatweb xclip xterm zip zsh zsh-autosuggestions zsh-syntax-highlighting
```

Herramientas de pentest/red-team/hacking muy grandes que pueden estar ya instaladas, se recomienda instalar por aparte ya que podrían tardar.

```bash
sudo apt install -y burpsuite metasploit-framework wireshark zaproxy
```

> Para WSL  `sudo apt install -y bat cmake command-not-found curl dnsutils ffuf fzf gcc gettext gettext-base gettext-doc gettext-el git gobuster gzip html2text htop httpie iptables jq lsd macchanger make metasploit-framework moreutils nano ncat neovim netdiscover netmask net-tools nmap openssl openvpn p7zip p7zip-full plocate proxychains python2 python3 python3-pip python-is-python3 ranger rlwrap starship suckless-tools tcpdump tor tree ufw unzip vim wget whatweb xclip xterm zip zsh zsh-autosuggestions zsh-syntax-highlighting`

#### Debian


```bash
sudo apt install -y alsa-utils bat cmake command-not-found curl dnsutils docker-compose docker.io flameshot fzf gcc gettext gettext-base gettext-doc gettext-el git gzip html2text htop httpie imagemagick iptables jq kitty lsd make moreutils nano ncat neovim netmask net-tools openssl openvpn p7zip p7zip-full plocate python3 python3-pip python-is-python3 ranger starship suckless-tools tree ufw unzip vim wget xclip xterm zip zsh zsh-autosuggestions zsh-syntax-highlighting
```

> Para WSL `sudo apt install -y bat cmake command-not-found curl dnsutils fzf gcc gettext gettext-base gettext-doc gettext-el git gzip html2text htop httpie iptables jq lsd make moreutils nano ncat neovim netmask net-tools openssl openvpn p7zip p7zip-full plocate python3 python3-pip python-is-python3 ranger starship suckless-tools tree ufw unzip vim wget xclip xterm zip zsh zsh-autosuggestions zsh-syntax-highlighting`

#### Extras


```bash
sudo apt update
sudo apt install -y libreoffice libreoffice-l10n-es libreoffice-help-es
```


### Herramientas externas y versiones

El instalador mantiene los paquetes de los repositorios ya configurados de cada sistema. Para herramientas independientes, [extras.py](scripts/extras.py) consulta las publicaciones oficiales al aplicar la instalación o actualizar. Necesita Python 3.8 o posterior, conexión HTTPS y una arquitectura x86_64 o ARM64. Puedes instalar los extras sin ejecutar el gestor del sistema.

```bash
bash install.sh --profile full --extras --dry-run
bash install.sh --profile full --extras --apply
bash install.sh --update --extras --apply
```

| Componente | Selección con extras | Procedencia |
| --- | --- | --- |
| fzf y Starship | Todos los perfiles | Últimas versiones estables de [fzf](https://github.com/junegunn/fzf/releases/latest) y [Starship](https://github.com/starship/starship/releases/latest). |
| Powerlevel10k | Zsh | Última publicación de [Powerlevel10k](https://github.com/romkatv/powerlevel10k/releases/latest). |
| Plugins sudo y git | Zsh | Misma revisión actual de [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh), incluida su biblioteca Git. |
| fnm y NvChad | Desarrollo | Último [fnm](https://github.com/Schniz/fnm/releases/latest) y revisión actual de [NvChad Starter](https://github.com/NvChad/starter). Se conserva una configuración existente de Neovim. |
| FiraCode Nerd Font | Escritorio fuera de WSL | Última publicación de [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/releases/latest). |
| pip2 | Solo con `--pip2` o si se activó antes | Última distribución estable universal de [pip en PyPI](https://pypi.org/project/pip/) compatible con Python 2. La herramienta se aísla de pip3. |

Los binarios y las fuentes se comprueban con SHA-256 publicado por el proveedor. Para los proyectos de código fuente se registra la etiqueta o revisión elegida. Las descargas se preparan antes de activar la nueva versión. Consulta `/opt/dotfiles/$UID/current/versions.json` para ver las versiones exactas. No se consulta la red en cada inicio de la terminal. El primer inicio de Neovim o del tema puede requerir descargas propias.

Los respaldos guardan enlaces a versiones en `/opt/dotfiles/$UID/releases/`. Consérvalas para poder restaurar los enlaces. En WSL configura la tipografía de la terminal de Windows desde el equipo anfitrión.

### Aplicaciones de instalación manual

LibreWolf, Brave y Visual Studio Code se consultan en los manuales de cada plataforma. El instalador no descarga sus paquetes, añade repositorios, importa claves ni ejecuta ayudantes de AUR.

| Plataforma | LibreWolf | Brave | Visual Studio Code |
| --- | --- | --- | --- |
| Kali, Debian y derivadas (.deb) | [Debian](https://librewolf.net/installation/debian/) | [Linux](https://brave.com/linux/) | [Debian y Ubuntu](https://code.visualstudio.com/docs/setup/linux#_debian-and-ubuntu-based-distributions) |
| Fedora y familia RPM | [Fedora y RHEL](https://librewolf.net/installation/rhel/) | [Linux](https://brave.com/linux/) | [Fedora y RHEL](https://code.visualstudio.com/docs/setup/linux) |
| Arch y derivadas | [Arch](https://librewolf.net/installation/arch/) | [AUR comunitario](https://aur.archlinux.org/packages/brave-bin) | [Guía para Arch](https://code.visualstudio.com/docs/setup/linux#_arch-linux-aur-package) |
| macOS (Darwin) | [macOS](https://librewolf.net/installation/macos/) | [Descarga oficial](https://brave.com/download/) | [macOS](https://code.visualstudio.com/docs/setup/mac) |
| Otras distribuciones | [Índice de LibreWolf](https://librewolf.net/installation/) | [Guía de Brave](https://brave.com/linux/) | [Guía de VS Code](https://code.visualstudio.com/docs/setup/linux) |

### Utilidades adicionales

Las herramientas de [bash-tools](https://github.com/marcvspt/bash-tools) son externas a este repositorio. Para instalarlas en `/opt/bin`, directorio que Bash y Zsh añaden al `PATH` si existe, ejecuta desde un directorio de trabajo independiente lo siguiente.

```bash
git clone https://github.com/marcvspt/bash-tools.git
sudo install -d /opt/bin
sudo install -m 755 bash-tools/*.sh /opt/bin/
```

### Fuentes

[Kitty](config/kitty/kitty.conf) usa `FiraCode Nerd Font Mono`. En Linux el instalador enlaza la familia en `~/.local/share/fonts/DotfilesFiraCode` y actualiza la caché si existe `fc-cache`. En macOS utiliza `~/Library/Fonts/DotfilesFiraCode`. Para instalación manual consulta [Nerd Fonts](https://www.nerdfonts.com/font-downloads) y [Noto Emoji](https://fonts.google.com/noto/specimen/Noto+Emoji).

### Extensiones de navegador

- [Wappalyzer - Technology profiler](https://www.wappalyzer.com/)
- [BuiltWith Technology Profiler](https://builtwith.com/toolbar)
- [User-Agent Switcher and Manager](https://github.com/ray-lothian/UserAgent-Switcher/)
- [FoxyProxy Browser Extension](https://github.com/foxyproxy/browser-extension)
- [IP Address and Domain Information](https://dnslytics.com/browser-extensions-addons-accelerators/)
- [RevEye Reverse Image Search](https://squobble.com/)
- [HackTools](https://github.com/LasCC/HackTools)
- [Privacy Badger](https://privacybadger.org/)
- [uBlock Origin/Lite](https://ublockorigin.com/)
- [JSON Viewer](https://github.com/pd4d10/json-viewer)
- [File Icon for GitHub, GitLab and Bitbucket](https://github.com/homerchen19/github-file-icons)
- [Dark Reader](https://github.com/darkreader/darkreader)

## Configuraciones

Las entradas [~/.bashrc](home/bashrc) y [~/.zshrc](home/zshrc) cargan los [módulos de terminal](opt/dotfiles) desde `/opt/dotfiles/$UID/`. El directorio pertenece a tu cuenta y tiene permisos 700. El instalador comprueba que `/opt` y `/opt/dotfiles` pertenezcan a root sin escritura de grupo ni pública. Si aplicaste las instrucciones antiguas de cambiar el propietario de `/opt`, revisa los permisos antes de continuar.

Los scripts siempre se copian a ese directorio, incluso en modo `link`. Las preferencias, temas personales y archivos que cada aplicación espera encontrar en tu cuenta permanecen en `$HOME`. El instalador migra las copias antiguas de módulos que registró previamente en `~/.config/dotfiles/`. El repositorio sigue siendo necesario para ejecutar `dotfiles update`.

Para personalizar el entorno, copia [settings.example](config/dotfiles/settings.example) como `~/.config/dotfiles/settings.conf` y edita los valores sin comillas. Puedes activar o desactivar los alias compartidos, fzf, fnm y el complemento de Git. `EDITOR` y `TERMINAL` son variables de entorno. `THEME` exporta `DOTFILES_THEME` para herramientas que lean esa variable.

Se prioriza fzf de los extras, seguido de la integración personal y la del sistema. Para conectarte a Wi-Fi utiliza `wifi_connect "nombre de la red"`. NetworkManager solicitará la contraseña si hace falta.

El actualizador se copia en `/opt/dotfiles/$UID/bin/sys-update.sh`. Las ayudas originales de `/opt/help/` permanecen bajo administración manual.

Si usas XTerm o Kitty, copia los archivos correspondientes. Puedes omitir este bloque si usas únicamente la terminal de Windows con WSL. Kitty carga [color.ini](config/kitty/color.ini) desde el mismo directorio que [kitty.conf](config/kitty/kitty.conf).

```bash
cp -i home/Xdefaults ~/.Xdefaults
mkdir -p ~/.config/kitty
cp -i config/kitty/kitty.conf config/kitty/color.ini ~/.config/kitty/
```

Los complementos de sugerencias y resaltado de Zsh se buscan en las rutas de la distribución. Con extras, el instalador añade los plugins sudo y git de Oh My Zsh. Si faltan, Zsh conserva la búsqueda en `/opt/zsh-sudo/` y `/opt/zsh-git/` para instalaciones anteriores.

Estas instrucciones configuran tu cuenta. Mantén los perfiles de `root` separados para evitar que una sesión privilegiada ejecute código modificable por tu usuario.

## Opcional

Puedes descargar fondos de pantalla de mi [colección de wallpapers](https://github.com/marcvspt/Wallpapers.git).

### TLD o dominio raíz personalizado en navegador web

**Nota:** *SOLO FUNCIONA EN NAVEGADORES BASADOS EN FIREFOX: firefox, waterfox, librewolf, etc.*

Es posible configurar **TLDs** personalizados en nuestro navegador para que se resuelvan normalmente sin tomarlo como una *query* de busqueda en la web. Debemos añadir una regla booleana como *True* en `about:config` de la *URL*, por ejemplo:

```url
browser.fixup.domainsuffixwhitelist.htb
```

`.htb` es el dominio raíz como `.com`, `.io`, `.org`, etc., ahora podemos poner `searcher.htb`, `lolipop.htb`, etc., y nos dirigirá al dominio personalizado.

![TLD o dominio raíz personalizado en navegador web](tld-htb-librewolf.png)

### Cambiar prompt

Bash intenta iniciar Starship y conserva el prompt clásico de Debian/Ubuntu como alternativa. Zsh busca Powerlevel10k primero en los extras y después en `~/powerlevel10k/`. Carga [home/p10k.zsh](home/p10k.zsh) cuando existe el tema. Si falta, conserva el prompt básico.

| Comando | Efecto |
| --- | --- |
| `dotprompt classic` | Prueba el prompt nativo en Bash o Zsh. |
| `dotprompt starship` | Prueba Starship en ambas shells. |
| `dotprompt arch` o `dotprompt generic` | Prueba un estilo de Bash. |
| `dotprompt p10k` | Prueba Powerlevel10k en Zsh. |
| `dotprompt classic --save` | Guarda el estilo para las próximas sesiones de la shell actual. |

El cambio temporal abre una shell hija. Escribe `exit` para regresar a la sesión anterior. Con `--save` se guarda la preferencia sin abrir otra shell. Los archivos `bash.prompt` y `zsh.prompt` en `~/.config/dotfiles/` tienen prioridad sobre `BASH_PROMPT` y `ZSH_PROMPT` de `settings.conf`. Si instalaste con `--prompt`, una actualización puede volver a aplicar ese valor.

Ambas shells comparten [config/starship.toml](config/starship.toml). Personaliza la copia en `~/.config/starship.toml`.

### Herramientas por default

Para establecer el navegador web por default hacemos lo siguiente:

```bash
sudo update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/bin/librewolf 100
sudo update-alternatives --config x-www-browser
##### Select librewolf
```

Cuando Neovim está disponible, los [alias compartidos](opt/dotfiles/aliases.sh) asignan `vi` y `vim` a `nvim`. [home/vimrc](home/vimrc) configura Vim. Si además quieres que `vi` abra Neovim fuera de esas sesiones, configura la alternativa del sistema.

```bash
sudo update-alternatives --install /usr/bin/vi vi /usr/bin/nvim 100
sudo update-alternatives --config vi
##### Select nvim
```

Se debe buscar los binarios en las rutas `bin` del sistema como:
- `/bin`
- `/usr/bin`
- `/usr/local/bin`
- `/sbin`
- `/usr/sbin`
- `/usr/local/sbin`

### Grupos y shell

La pertenencia a `docker`, `tcpdump`, `wireshark` o `www-data` se administra por separado. Revisa los permisos que necesita cada cuenta antes de cambiar sus grupos. El instalador conserva los grupos existentes.

Para elegir Zsh como shell de inicio de la cuenta actual, incluye `--login-shell zsh` al instalar. El instalador comprueba que la ruta del ejecutable figure en `/etc/shells`. Para volver a Bash usa `chsh -s "$(command -v bash)"` si esa ruta está autorizada y vuelve a iniciar sesión.

## Errores y soluciones

Consulta [Errores.md](Errores.md) para problemas frecuentes.

## Licencia

Las aportaciones propias de este proyecto se distribuyen bajo [GNU GPL versión 3 exclusivamente](LICENSE) (`GPL-3.0-only`). Los componentes de terceros conservan sus licencias y avisos originales.
