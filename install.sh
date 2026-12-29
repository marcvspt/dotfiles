#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
if (( BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 4) )); then
    echo 'Se necesita Bash 4.4 o posterior.' >&2
    exit 2
fi
umask 077
repo=$(cd "$(dirname "$0")" && pwd -P)
source "$repo/opt/bin/sys-update.sh"
die() { message error "$*" >&2; exit 1; }
usage() {
    message info 'Dotfiles | Instalación y mantenimiento'
    cat <<'HELP'
bash install.sh [--profile standard|server|cyber] [--wsl]
  [--shell bash|zsh|both] [--mode copy|link]
  [--prompt classic|starship|arch|generic|p10k] [--packages] [--dry-run|--apply]
  [--extras|--no-extras] [--pip2] [--login-shell bash|zsh]
  [--bash-tools] [--help-files] [--root-config]
  [--default-browser librewolf] [--default-vi nvim] [--groups docker,tcpdump,wireshark,www-data]
  [--system-updated (solo macOS y gestores desconocidos)]
  [--backup|--restore [ID]|--uninstall|--update|--status|--doctor]
bash install.sh --status|--doctor [--root] [--help-files]
bash install.sh --restore-system ID [--dry-run|--apply]
Sin --apply solo muestra el plan. --update usa la copia local del repositorio.
Al instalar o actualizar, --apply acepta las confirmaciones del gestor de paquetes en Linux.
--wsl omite las aplicaciones gráficas en Linux. En macOS usa --profile server.
HELP
}
action=install
detect_system
choose_manager
default_profile=standard
profile=$default_profile
force_wsl=0
saved_wsl=''
shells=both
mode=copy
prompt=''
apply=0
packages_requested=0
extras=auto
tools=0
help_files=0
root_config=0
system_release=''
check_root=0
legacy=0
system_updated=0
login_shell=''
browser_choice=''
vi_choice=''
account_groups=''
snapshot=''
explicit=0
dry=0
interactive=0
if [[ $# == 0 && -t 0 ]]; then interactive=1; fi
while (( $# )); do
    case $1 in
        --help|-h) usage; exit ;;
        --apply) apply=1 ;;
        --dry-run) dry=1 ;;
        --packages) packages_requested=1 ;;
        --wsl) force_wsl=1 ;;
        --extras) extras=1 ;;
        --no-extras) extras=0 ;;
        --bash-tools) tools=1 ;;
        --help-files) help_files=1 ;;
        --root-config) root_config=1 ;;
        --root) check_root=1 ;;
        --restore-system)
            [[ $action == install && ${2:-} =~ ^[0-9a-f]{16}$ ]] || die 'Usa --restore-system ID'
            action=restore-system
            snapshot=$2
            shift ;;
        --pip2) legacy=1 ;;
        --system-updated) system_updated=1 ;;
        --default-browser|--default-vi|--groups)
            [[ -n ${2:-} && $2 != --* ]] || die "Falta valor para $1"
            case $1 in
                --default-browser) browser_choice=$2 ;;
                --default-vi) vi_choice=$2 ;;
                --groups) account_groups=$2 ;;
            esac
            shift ;;
        --login-shell)
            [[ ${2:-} == bash || ${2:-} == zsh ]] || die 'Elige bash o zsh para iniciar sesión'
            login_shell=$2
            shift ;;
        --profile|--shell|--mode|--prompt)
            [[ $# -gt 1 && $2 != --* ]] || die "Falta valor para $1"
            case $1 in
                --profile) profile=$2 ;;
                --shell) shells=$2 ;;
                --mode) mode=$2 ;;
                --prompt) prompt=$2 ;;
            esac
            explicit=1
            shift ;;
        --backup|--restore|--uninstall|--update|--status|--doctor)
            [[ $action == install ]] || die 'Elige una sola acción'
            action=${1#--}
            if [[ $action == restore && ${2:-} != -* && -n ${2:-} ]]; then snapshot=$2; shift; fi ;;
        *) die "Opción desconocida: $1" ;;
    esac
    shift
done
if (( dry && apply )); then die 'Elige --dry-run o --apply'; fi
if (( check_root )); then
    [[ $action == status || $action == doctor ]] || die '--root requiere --status o --doctor'
    root_config=1
fi
[[ $HOME == /* && $HOME != / && -d $HOME ]] || die 'HOME inválido'
state=$HOME/.local/state/dotfiles
if (( interactive )); then
    usage
    read -rp "Perfil [$default_profile]: " profile
    profile=${profile:-$default_profile}
    if [[ $distro != darwin && $wsl == 0 ]]; then
        read -rp '¿Forzar el modo WSL sin interfaz gráfica? [s/N] ' answer
        if [[ $answer == s ]]; then force_wsl=1; fi
    fi
    read -rp 'Shell [both]: ' shells
    shells=${shells:-both}
    read -rp 'Prompt [predeterminado]: ' prompt
    read -rp '¿Incluir paquetes? [s/N] ' answer
    if [[ $answer == s ]]; then packages_requested=1; fi
    read -rp '¿Incluir utilidades de bash-tools? [s/N] ' answer
    if [[ $answer == s ]]; then tools=1; fi
    read -rp '¿Instalar las ayudas compartidas en /opt/help? [s/N] ' answer
    if [[ $answer == s ]]; then help_files=1; fi
    read -rp '¿Configurar también root con copias independientes? [s/N] ' answer
    if [[ $answer == s ]]; then root_config=1; fi
    read -rp 'Shell de inicio (bash/zsh, vacío conserva la actual): ' login_shell
    read -rp '¿Personalizar alternativas o grupos? [s/N] ' answer
    if [[ $answer == s ]]; then
        read -rp 'Navegador del sistema (librewolf, vacío conserva el actual): ' browser_choice
        read -rp 'Alternativa del sistema para vi (nvim, vacío conserva la actual): ' vi_choice
        message warn 'docker equivale a root. Elige solo los grupos necesarios.'
        read -rp 'Grupos separados por comas (docker,tcpdump,wireshark,www-data) [ninguno]: ' account_groups
    fi
    read -rp '¿Aplicar la selección? [s/N] ' answer
    if [[ $answer == s ]]; then apply=1; fi
fi
if (( apply && EUID == 0 )); then die 'Ejecuta como usuario normal'; fi
source "$repo/scripts/system.sh"
if [[ $action == restore-system ]]; then
    [[ $explicit == 0 && $packages_requested == 0 && $tools == 0 && $help_files == 0 && $root_config == 0 && $extras == auto && $legacy == 0 && $force_wsl == 0 && $system_updated == 0 && -z $browser_choice$vi_choice$account_groups$login_shell ]] || die 'Restaura el sistema por separado'
    manage_system
    exit
fi
if [[ $action == status || $action == doctor ]]; then
    (( !tools )) || die '--bash-tools requiere instalar o actualizar'
elif (( tools || root_config || help_files )); then
    [[ $action == install || $action == update ]] || die 'Estas opciones requieren instalar o actualizar'
fi
if (( tools )) && [[ $extras == 0 ]]; then die 'No combines --bash-tools con --no-extras'; fi
for entry in selection repository latest errors.log backups base; do
    [[ ! -L $state/$entry ]] || die "Enlace inesperado en el estado: $entry"
done
if [[ $action != install && $explicit == 1 ]]; then die 'Para cambiar la selección usa --profile sin otra acción'; fi
if [[ $action != install && $action != update && $packages_requested == 1 ]]; then die 'Paquetes solo al instalar o actualizar'; fi
if [[ $action != install && -f $state/selection ]]; then
    IFS=':' read -r profile components shells mode prompt saved_wsl < "$state/selection"
    if [[ -z $saved_wsl ]]; then
        old_profile=$profile
        case $profile in
            full|cybersecurity) profile=cyber ;;
            minimal|desktop|developer) profile=standard ;;
            custom)
                profile=standard
                if [[ ,$components, == *,cybersecurity,* ]]; then profile=cyber; fi ;;
        esac
        message warn "Selección anterior: $old_profile → $profile. Revisa el plan antes de aplicar."
    fi
elif [[ $action == update || $action == uninstall ]]; then
    die 'No hay instalación registrada'
fi
case $shells in bash|zsh|both) ;; *) die 'Shell inválida' ;; esac
if [[ -n $login_shell ]]; then
    [[ $login_shell == bash || $login_shell == zsh ]] || die 'Shell de inicio inválida'
    [[ $action == install && ( $shells == both || $login_shell == "$shells" ) ]] || die 'La shell de inicio debe estar incluida en la instalación'
    if (( apply )) && [[ -n ${DOTFILES_STAGE:-} ]]; then die 'No se cambian cuentas en pruebas'; fi
fi
case $mode in copy|link) ;; *) die 'Modo inválido' ;; esac
case $prompt in
    ''|classic|starship) ;;
    arch|generic) [[ $shells == bash ]] || die 'Selecciona --shell bash' ;;
    p10k) [[ $shells == zsh ]] || die 'Selecciona --shell zsh' ;;
    *) die 'Prompt inválido' ;;
esac
if [[ $saved_wsl == 1 ]]; then force_wsl=1; fi
if (( force_wsl )); then
    [[ $distro != darwin ]] || die '--wsl solo está disponible en Linux'
    wsl=1
fi
source "$repo/scripts/opt.sh"
validate_opt
source "$repo/scripts/files.sh"
if [[ $extras != 0 && -L $opt_dir/tools && -d $state/base ]]; then tools=1; fi
fnm_only=0
if [[ $extras == auto ]]; then
    extras=0
    if [[ $action == status || $action == doctor ]] && recorded "$state/base/opt/dotfiles/current"; then extras=1; fi
    if [[ $profile == cyber && $packages_requested == 1 ]] || [[ -L $opt_dir/current ]] || (( legacy )); then extras=1; fi
    if [[ $family != unknown && $extras == 0 && ( $packages_requested == 1 || -L $opt_dir/bin/fnm ) ]]; then fnm_only=1; fi
fi
if [[ -x $opt_dir/current/bin/pip2 ]]; then legacy=1; fi
if (( extras )); then tools=1; fi
if (( legacy && !extras )) && [[ ! -L $opt_dir/current ]]; then die 'Usa --pip2 con extras'; fi
if (( wsl )); then
    message warn 'WSL: se omiten los componentes gráficos.'
fi
message info "$distro | $profile | $shells | $mode"
source "$repo/scripts/packages.sh"
source "$repo/scripts/node.sh"
source "$repo/scripts/preferences.sh"
select_packages
validate_preferences
if (( apply )) && [[ -n ${DOTFILES_STAGE:-} && ( $action == install || $action == update ) ]] &&
    (( root_config || help_files || tools )); then
    die 'Descargas y operaciones de sistema bloqueadas en pruebas'
fi
if [[ $action == install || $action == update ]]; then
    before_install
fi
if [[ $action == status || $action == doctor ]]; then
    result=0
    if (( root_config || help_files )); then manage_system || result=1; fi
    manage_files || result=1
    exit "$result"
fi
manage_files
if (( root_config || help_files )); then manage_system; fi
apply_preferences
if [[ -n $login_shell ]]; then
    message step "Shell de inicio para la cuenta actual: $login_shell"
    if (( apply )); then
        executable=$(command -v "$login_shell") || die "Falta $login_shell"
        grep -Fxq "$executable" /etc/shells || die "Shell ausente de /etc/shells: $executable"
        chsh -s "$executable"
    fi
fi
