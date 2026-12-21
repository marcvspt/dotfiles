# Dotfiles 🛠️

Configuración de terminal para **Kali Linux y Debian**. Incluye perfiles de Bash y Zsh, prompts, alias, editores, Kitty, XTerm y htop. Puedes revisar los cambios antes de instalarlos y recuperar la configuración anterior.

| Quiero… | Ir a |
| --- | --- |
| 🚀 Preparar una máquina nueva | [Inicio rápido](#inicio-rápido) · [Perfiles y distribuciones](#perfiles-y-distribuciones) |
| 🎨 Personalizar la terminal | [Archivos y preferencias](#archivos-y-preferencias) · [Cambiar prompt](#cambiar-prompt) · [Fuentes](#fuentes) |
| Dividir la pantalla y consultar atajos | [Kitty en Linux](kitty.md) · [Windows Terminal con WSL](windows-terminal.md) |
| ⚙️ Elegir navegador, editor, grupos o shell | [Preferencias del sistema](#preferencias-del-sistema) |
| 📦 Instalar herramientas adicionales | [Versiones externas](#herramientas-externas-y-versiones) · [Aplicaciones manuales](#aplicaciones-de-instalación-manual) |
| 🌐 Configurar el navegador | [Extensiones](#extensiones-de-navegador) · [Certificados de Burp Suite y ZAP](#certificados-de-burp-suite-y-zap) · [Dominios locales](#dominios-locales-y-tld-personalizados) |
| 🔧 Mantener o recuperar el entorno | [Respaldos](#respaldos-y-mantenimiento) · [Actualización del sistema](#actualización-del-sistema) · [Errores y soluciones](Errores.md) |

<a id="inicio-rápido"></a>

## 🚀 Inicio rápido

Usa una cuenta normal con Bash 4.4 o posterior. Para instalar en Kali o Debian necesitas acceso a `sudo` y conexión a los repositorios del sistema. Los extras requieren Python 3.8 o posterior. Si ya tienes el repositorio, abre su directorio y omite la clonación.

```bash
git clone https://github.com/marcvspt/dotfiles.git
cd dotfiles
```

### 1. Revisar el plan

```bash
bash install.sh --profile cyber --shell both --packages --dry-run
```

Revisa la distribución detectada, las rutas de destino y los paquetes. La simulación no escribe archivos, descarga extras ni consulta qué versiones de paquetes están disponibles. Para elegir las opciones con un asistente, ejecuta `bash install.sh` sin argumentos en una terminal.

### 2. Aplicar la selección

> ⚠️ **La instalación y `--update --apply` actualizan primero el sistema**, incluso si omites `--packages`. En Kali y Debian se ejecutan `sudo apt update` y `sudo apt full-upgrade`. Revisa las posibles eliminaciones antes de aceptar. Un fallo detiene el proceso. El respaldo de dotfiles no revierte operaciones del gestor de paquetes.

```bash
bash install.sh --profile cyber --shell both --packages --apply
```

Se recomienda reiniciar la máquina después de la actualización. En WSL reinicia la distribución. El instalador muestra el aviso y continúa sin reiniciar automáticamente.

### 3. Comprobar el resultado

Abre otra terminal y conserva la anterior hasta confirmar que todo funciona. Desde la raíz del repositorio ejecuta lo siguiente.

```bash
bash install.sh --status
bash install.sh --doctor
```

**✅ Resultado esperado.** `--status` termina con código 0 si los archivos seleccionados coinciden. `--doctor` revisa también herramientas, plugins, entorno y paquetes de APT. Los avisos sobre herramientas opcionales pueden aparecer aunque el código sea 0. Si algo falta, consulta [Errores.md](Errores.md).

<a id="perfiles-y-distribuciones"></a>

## 📦 Perfiles y distribuciones

### Kali, Debian y familia APT

Los tres perfiles comparten los [paquetes de consola](packages/apt/server.txt). Con `--packages` se solicita la selección de la tabla. Sin esa opción se gestionan los archivos de configuración. La selección de Zsh añade [tres paquetes](packages/apt/zsh.txt) para la shell y sus complementos.

| Perfil | Qué incluye | Con `--wsl` |
| --- | --- | --- |
| `standard` (predeterminado) | Terminal, desarrollo, Docker, utilidades de servidor y [escritorio](packages/apt/standard.txt). | La misma selección de paquetes que `server`. |
| `server` | Todo lo que funciona sin escritorio, incluidos Docker, compiladores, Neovim, fzf y Starship. | Sin cambios. |
| `cyber` | El antiguo `full`. Incluye `standard`, [seguridad](packages/apt/cyber.txt) y, en Kali, [utilidades de consola](packages/apt/kali.txt) y [aplicaciones gráficas](packages/apt/kali-desktop.txt). | Conserva la parte de consola y seguridad. |

**WSL y WSLg se detectan automáticamente.** Usa `--wsl` para forzar el mismo filtro. Se guarda en la selección de APT para futuras actualizaciones. Para dejar de forzarlo, vuelve a instalar el perfil sin la opción. La detección automática seguirá activa.

- `standard --wsl` y `cyber --wsl` omiten Kitty, XTerm, Flameshot, las fuentes de emoji de escritorio, `suckless-tools`, `xclip` y LibreOffice con idioma y ayuda en español. En Kali, `cyber --wsl` también omite Chromium, Tor Browser Launcher y Wireshark.
- Se omiten `~/.Xdefaults`, la configuración de Kitty y la descarga de FiraCode Nerd Font. En Windows Terminal, instala y selecciona la fuente en Windows.
- En `server` y WSL se usa `--no-install-recommends`. APT aún puede resolver dependencias obligatorias. Cambiar el perfil no desinstala paquetes ni borra configuraciones anteriores.

### Otras familias

[Arch](packages/arch), [Fedora](packages/fedora) y [Homebrew](packages/brew) conservan los perfiles anteriores (`minimal`, `desktop`, `developer`, `cybersecurity`, `server`, `full` y `custom`). La opción explícita `--wsl` se limita a APT.

| Detección | Gestor preferido | Alternativa si falta |
| --- | --- | --- |
| Debian, Kali, Ubuntu, Linux Mint y Parrot | `apt` | `apt-get` |
| Fedora | `dnf` | `yum` |
| Arch Linux | `pacman` | — |
| macOS con Bash moderno | `brew` | — |

Para otras distribuciones se consulta `ID_LIKE` y se intenta identificar la familia Debian, Fedora o Arch. Se usa el gestor alternativo solo cuando falta el preferido. La compatibilidad fuera de Kali y Debian es experimental. Los sistemas sin catálogo admiten gestionar archivos sin paquetes.

En macOS, [actualiza primero el sistema](https://support.apple.com/en-us/108382) y confirma el paso con `--system-updated`. En sistemas sin gestor compatible también debes confirmar la actualización manual. Esta opción no salta la actualización automática cuando hay un gestor Linux reconocido.

### Opciones del instalador

- `--shell bash|zsh|both` elige los perfiles de inicio. Por defecto se incluyen ambos. Solo `--login-shell bash` o `--login-shell zsh` cambia la shell de inicio de tu cuenta con `chsh`. Este cambio queda fuera del respaldo.
- `--mode copy` copia archivos. Con `--mode link` los cambios en el repositorio se reflejan directamente en tu cuenta. Conserva el repositorio en una ruta estable y de confianza.
- `--prompt classic|starship` funciona con ambas shells. También puedes elegir `arch` o `generic` para Bash y `p10k` para Zsh al seleccionar una sola shell.
- `--packages` instala los paquetes del perfil después de la actualización general del sistema. El gestor conserva sus confirmaciones.
- `--extras` busca las versiones externas más recientes. Se activa con `cyber --packages` en APT, con `full --packages` en los demás gestores y al actualizar una instalación con extras activos. Usa `--no-extras` para omitir la descarga.
- `--pip2` incluye el último wheel de pip compatible con Python 2.7. Implica `--extras` y requiere un intérprete `python2.7` para funcionar.
- `--help` muestra las opciones. La primera instalación puede solicitar `sudo` para crear el directorio privado en `/opt`.

Para revisar los perfiles APT sin instalar nada, compara estas simulaciones.

```bash
bash install.sh --profile standard --packages --dry-run
bash install.sh --profile server --packages --dry-run
bash install.sh --profile cyber --wsl --packages --dry-run
```

Si ya tenías un perfil antiguo de APT, comprueba `bash install.sh --update --packages --dry-run`. El instalador muestra la conversión antes de aplicar. `full` y `cybersecurity` pasan a `cyber`, `server` conserva su nombre y el resto pasa a `standard`, salvo `custom` con seguridad, que pasa a `cyber`. APT omite paquetes sin candidato y avisa cuáles faltan.

### Herramientas externas y versiones

El instalador mantiene los paquetes de los repositorios ya configurados de cada sistema. Para herramientas independientes, [extras.py](scripts/extras.py) consulta las publicaciones oficiales al aplicar la instalación o actualizar. Necesita Python 3.8 o posterior, conexión HTTPS y una arquitectura x86_64 o ARM64. Puedes instalar los extras sin ejecutar el gestor del sistema.

```bash
bash install.sh --profile cyber --extras --dry-run
bash install.sh --profile cyber --extras --apply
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

<a id="archivos-y-preferencias"></a>

## 🎨 Archivos y preferencias

Las entradas [~/.bashrc](home/bashrc) y [~/.zshrc](home/zshrc) cargan los [módulos de terminal](opt/dotfiles) desde `/opt/dotfiles/$UID/`. El directorio pertenece a tu cuenta y tiene permisos 700. El instalador comprueba que `/opt` y `/opt/dotfiles` pertenezcan a root sin escritura de grupo ni pública. Si aplicaste las instrucciones antiguas de cambiar el propietario de `/opt`, revisa los permisos antes de continuar.

Los scripts siempre se copian a ese directorio, incluso en modo `link`. Las preferencias, temas personales y archivos que cada aplicación espera encontrar en tu cuenta permanecen en `$HOME`. El instalador migra las copias antiguas de módulos que registró previamente en `~/.config/dotfiles/`. El repositorio sigue siendo necesario para ejecutar `dotfiles update`.

| Origen | Destino |
| --- | --- |
| [Nano](home/nanorc) y [Vim](home/vimrc) | `~/.nanorc` y `~/.vimrc` |
| [htop](config/htop/htoprc) y [Starship](config/starship.toml) | `~/.config/htop/htoprc` y `~/.config/starship.toml` |
| [Powerlevel10k](home/p10k.zsh) | `~/.p10k.zsh` al seleccionar Zsh |
| [XTerm](home/Xdefaults) y [Kitty](config/kitty) | `~/.Xdefaults` y `~/.config/kitty/` en perfiles de escritorio. Conserva `kitty.conf` y `color.ini` juntos. |

Para personalizar el entorno, copia [settings.example](config/dotfiles/settings.example) como `~/.config/dotfiles/settings.conf` y edita los valores sin comillas. Puedes activar o desactivar los alias compartidos, fzf, fnm y el complemento de Git. `EDITOR` y `TERMINAL` son variables de entorno. `THEME` exporta `DOTFILES_THEME` para herramientas que lean esa variable.

Se prioriza fzf de los extras, seguido de la integración personal y la del sistema. Para conectarte a Wi-Fi utiliza `wifi_connect "nombre de la red"`. NetworkManager solicitará la contraseña si hace falta.

El actualizador se copia en `/opt/dotfiles/$UID/bin/sys-update.sh`. Las ayudas originales de `/opt/help/` permanecen bajo administración manual.

Crea la copia solo si todavía no existe.

```bash
cp -i ~/.config/dotfiles/settings.example ~/.config/dotfiles/settings.conf
```

Los complementos de sugerencias y resaltado de Zsh se buscan en las rutas de la distribución. Si faltan los plugins de Oh My Zsh de los extras, se conservan las rutas antiguas `/opt/zsh-sudo/` y `/opt/zsh-git/`.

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

### Fuentes

[Kitty](config/kitty/kitty.conf) usa `FiraCode Nerd Font Mono`. En Linux el instalador enlaza la familia en `~/.local/share/fonts/DotfilesFiraCode` y actualiza la caché si existe `fc-cache`. En macOS utiliza `~/Library/Fonts/DotfilesFiraCode`. Para instalación manual consulta [Nerd Fonts](https://www.nerdfonts.com/font-downloads) y [Noto Emoji](https://fonts.google.com/noto/specimen/Noto+Emoji).

<a id="respaldos-y-mantenimiento"></a>

## 💾 Respaldos y mantenimiento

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

<a id="actualización-del-sistema"></a>

## 🔧 Actualización del sistema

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

<a id="instalaciones-manuales"></a>

## 📥 Instalaciones manuales

### Aplicaciones de instalación manual

LibreWolf, Brave y Visual Studio Code se consultan en los manuales de cada plataforma. El instalador no descarga sus paquetes, añade repositorios, importa claves ni ejecuta ayudantes de AUR.

| Plataforma | LibreWolf | Brave | Visual Studio Code |
| --- | --- | --- | --- |
| Kali, Debian y derivadas (.deb) | [Debian](https://librewolf.net/installation/debian/) | [Linux](https://brave.com/linux/) | [Debian y Ubuntu](https://code.visualstudio.com/docs/setup/linux#_debian-and-ubuntu-based-distributions) |
| Fedora y familia RPM | [Fedora y RHEL](https://librewolf.net/installation/rhel/) | [Linux](https://brave.com/linux/) | [Fedora y RHEL](https://code.visualstudio.com/docs/setup/linux) |
| Arch y derivadas | [Arch](https://librewolf.net/installation/arch/) | [AUR comunitario](https://aur.archlinux.org/packages/brave-bin) | [Guía para Arch](https://code.visualstudio.com/docs/setup/linux#_arch-linux-aur-package) |
| macOS (Darwin) | [macOS](https://librewolf.net/installation/macos/) | [Descarga oficial](https://brave.com/download/) | [macOS](https://code.visualstudio.com/docs/setup/mac) |
| Otras distribuciones | [Índice de LibreWolf](https://librewolf.net/installation/) | [Guía de Brave](https://brave.com/linux/) | [Guía de VS Code](https://code.visualstudio.com/docs/setup/linux) |

Las [bash-tools](https://github.com/marcvspt/bash-tools) se administran por separado en `/opt/bin`. Las shells incorporan esa ruta si existe. También puedes consultar la [colección de fondos de pantalla](https://github.com/marcvspt/Wallpapers.git).

<a id="preferencias-del-sistema"></a>

## ⚙️ Preferencias del sistema

En APT, XTerm y Kitty se configuran automáticamente con `standard` o `cyber` fuera de WSL. El instalador copia o enlaza `~/.Xdefaults`, `kitty.conf` y `color.ini` aunque omitas `--packages`. Para instalar también las aplicaciones del catálogo, incluye `--packages`.

Las siguientes opciones se eligen en el asistente o en la línea de comandos. Se aplican solo durante la instalación. El instalador no las repite con `--update` ni las revierte con `--uninstall`.

| Opción | Alcance | Resultado |
| --- | --- | --- |
| `--default-browser librewolf` | Sistema, familia APT | Selecciona `/usr/bin/librewolf` para `x-www-browser` si ya está instalado. La preferencia gráfica del escritorio puede ser distinta. |
| `--default-vi nvim` | Sistema, familia APT | Selecciona `/usr/bin/nvim` para `vi`. Dentro de Bash y Zsh existen además [alias para vi y vim](opt/dotfiles/aliases.sh). |
| `--login-shell zsh` | Cuenta actual | Cambia la shell con `chsh` si la ruta figura en `/etc/shells`. También admite `bash`. |
| `--groups wireshark,tcpdump` | Cuenta actual, Linux | Añade solo los grupos existentes que falten. Conserva las membresías actuales. El cambio se activa al volver a iniciar sesión. |

Ejemplo para revisar una instalación de escritorio con LibreWolf previamente instalado y Neovim como editor de `vi`. Cambia `--dry-run` por `--apply` tras revisar el plan.

```bash
bash install.sh --profile standard --packages --shell both \
  --default-browser librewolf --default-vi nvim --login-shell zsh --dry-run
```

Las alternativas se registran con prioridad 100 si el ejecutable existe pero aún no figura como candidato. Si falta, se omite con un aviso. Para elegir otra aplicación usa `sudo update-alternatives --config x-www-browser` o `sudo update-alternatives --config vi`. Consulta el [manual de Debian](https://manpages.debian.org/trixie/dpkg/update-alternatives.1.en.html).

Puedes solicitar `docker`, `tcpdump`, `wireshark` y `www-data` separados por comas. Selecciona solo los necesarios. **El grupo docker concede privilegios equivalentes a root.** Consulta la [advertencia de Docker](https://docs.docker.com/engine/install/linux-postinstall/) y el [manual de usermod](https://manpages.debian.org/trixie/passwd/usermod.8.en.html).

<a id="navegadores"></a>

## 🌐 Navegadores

### Extensiones de navegador

- [OPSEC Lens](https://github.com/Ivancastl/opsec-lens) para Chrome y navegadores compatibles con Manifest V3.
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

### Certificados de Burp Suite y ZAP

Para probar tu propia aplicación HTTPS con un navegador externo en Kali o Debian, exporta el certificado público de la autoridad certificadora (CA) de tu herramienta y sigue los pasos de tu navegador. Burp Suite y ZAP generan autoridades distintas. Si usas ambas herramientas, repite la importación con cada archivo.

> **Usa una cuenta de laboratorio o una máquina virtual dedicada.** Confiar en una CA permite que quien controle su clave privada emita certificados que el navegador aceptará para cualquier sitio. El almacén de confianza puede compartirse con otras aplicaciones. Importa únicamente certificados de tu propia instalación y evita las sesiones personales durante las pruebas.

#### Exportar desde Burp Suite

1. Abre Burp Suite y, en la pestaña **Proxy**, pulsa **Proxy settings**.
2. En **Proxy listeners**, pulsa **Import / export CA certificate**.
3. En **Export**, selecciona **Certificate in DER format** y pulsa **Next**. Evita las opciones que incluyen la clave privada.
4. Elige una carpeta temporal, guarda el archivo como `burp-ca.der` y termina el asistente.

Consulta la [guía de certificados de PortSwigger](https://portswigger.net/burp/documentation/desktop/tools/proxy/manage-certificates).

#### Exportar desde ZAP

1. Abre ZAP y entra en **Tools → Options**.
2. Despliega **Network** y selecciona **Server Certificates**.
3. En la sección de la CA raíz, pulsa **Save** y guarda el certificado como `zap_root_ca.cer` en una carpeta temporal.
4. Cierra las opciones. Conserva la CA actual para que coincida con la que vas a importar.

Consulta la [guía de certificados de ZAP](https://www.zaproxy.org/docs/desktop/addons/network/options/servercertificates/).

#### Importar en Firefox, LibreWolf y derivados

1. Abre `about:preferences#privacy` en el navegador de pruebas.
2. En **Seguridad → Certificados**, pulsa **Ver certificados**.
3. Selecciona **Autoridades → Importar**.
4. Elige `burp-ca.der` o `zap_root_ca.cer`. Si no aparece, cambia el filtro del selector a **Todos los archivos**.
5. Verifica que la autoridad corresponda a tu herramienta. Marca únicamente la opción de confiar en esta CA para identificar sitios web.
6. Pulsa **Aceptar**, cierra el administrador y reinicia el navegador.

Consulta la [guía de PortSwigger para Firefox](https://portswigger.net/burp/documentation/desktop/external-browser-config/certificate/ca-cert-firefox).

#### Importar en Chromium, Chrome, Brave y derivados

1. Abre **Configuración → Privacidad y seguridad → Seguridad** y busca **Gestionar certificados**. En Chrome y Chromium también puedes abrir `chrome://certificate-manager/`.
2. En **Certificados locales**, busca los certificados añadidos por el usuario. En **Certificados de confianza**, pulsa **Importar**. Si aparece el administrador clásico, usa **Autoridades → Importar**.
3. Selecciona `burp-ca.der` o `zap_root_ca.cer`. Si hace falta, elige **Todos los archivos**.
4. Revisa la autoridad y confirma la importación. Si aparece un selector de usos, habilita únicamente la identificación de sitios web.
5. Comprueba que la CA aparezca entre las autoridades de confianza. Cierra todas las ventanas del navegador y vuelve a abrirlo.

Consulta la [guía de PortSwigger para Chrome en Linux](https://portswigger.net/burp/documentation/desktop/external-browser-config/certificate/ca-cert-chrome-linux).

#### Comprobar y retirar la confianza

1. Comprueba que el navegador use el proxy de la herramienta elegida. La importación del certificado no configura el proxy.
2. Visita una página HTTPS de tu aplicación de prueba. Abre los detalles del certificado desde el icono junto a la dirección y comprueba que el emisor corresponda a la CA que importaste. Si aparece un aviso de seguridad, revisa la CA y el proxy antes de continuar.
3. Al terminar, desactiva el proxy y vuelve al administrador de certificados. Selecciona únicamente la CA de pruebas. En Firefox pulsa **Eliminar o dejar de confiar**. En Chromium abre el menú de la entrada y elige **Eliminar**.
4. Reinicia el navegador y comprueba que la CA ya no figure como confiable. Borrar el archivo descargado no retira la confianza.

### Dominios locales y TLD personalizados

Si al escribir `equipo.htb` se abre el buscador, prueba la dirección completa, por ejemplo `https://equipo.htb/`. Si el navegador intenta abrir el sitio pero no encuentra el servidor, comprueba primero la [resolución del nombre](#resolución-de-dominios-mediante-etchosts).

#### Firefox, LibreWolf y derivados

Para que el navegador interprete los nombres terminados en `.htb` como direcciones web, prueba este ajuste.

1. Abre `about:config` y busca `browser.fixup.domainsuffixwhitelist.htb`.
2. Si tu versión admite esta preferencia, establece el valor booleano en `true`.
3. Prueba el nombre en la barra de direcciones. Si no funciona, consulta [Dominios y certificados](Errores.md#dominios-y-certificados). Para deshacer el ajuste, restablece la preferencia o elimina la entrada que creaste.

![Preferencia para el sufijo .htb en LibreWolf](tld-htb-librewolf.png)

#### Chromium, Chrome, Brave y Edge

Para abrir un nombre con un sufijo que el navegador no reconoce, añade una barra al final o escribe el protocolo. El [código de la barra de direcciones de Chromium](https://chromium.googlesource.com/chromium/src/+/27c7fe6e7a57093e09bcdb675cc6cfedac716110/components/omnibox/browser/autocomplete_input.cc#502) distingue estas entradas de una búsqueda.

| Escribe | Cuándo usarlo |
| --- | --- |
| `equipo.htb/` | Para indicar que quieres abrir una dirección sin especificar el protocolo. |
| `https://equipo.htb/` | Si el servicio usa HTTPS. |
| `http://equipo.htb/` | Si el servicio local solo ofrece HTTP. |

#### Resolución de dominios mediante /etc/hosts

En Kali o Debian, comprueba el nombre en el sistema donde se ejecuta **el navegador**. Si lo abres en Windows y el servicio está en WSL, editar únicamente el archivo de WSL puede no resolver el nombre en Windows.

1. Ejecuta `getent hosts equipo.htb`. Si devuelve la IP correcta, no hace falta editar nada.
2. Si el nombre no existe en tu DNS, abre `sudoedit /etc/hosts` y comprueba que no haya otra entrada para el mismo nombre.
3. Añade la IP y el nombre separados por un espacio. Este ejemplo sirve si la aplicación se ejecuta en la misma máquina que el navegador.

   ```text
   127.0.0.1 equipo.htb
   ```

4. Guarda el archivo, repite `getent hosts equipo.htb` y abre la dirección con el protocolo y el puerto de tu servicio.
5. Cuando termines, elimina solo la línea que añadiste.

Cada entrada se aplica a los nombres indicados. Para resolver automáticamente todos los subdominios de un sufijo necesitas configurar DNS.

<a id="mantenimiento-del-proyecto"></a>

## 🤝 Mantenimiento del proyecto

Consulta la [guía de contribución](CONTRIBUTING.md), las [instrucciones para agentes](AGENTS.md) y el [historial de cambios](CHANGELOG.md).

<a id="licencia"></a>

## 📄 Licencia

Las aportaciones propias de este proyecto se distribuyen bajo [GNU GPL versión 3 exclusivamente](LICENSE) (`GPL-3.0-only`). Los componentes de terceros conservan sus licencias y avisos originales.
