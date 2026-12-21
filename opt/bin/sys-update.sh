#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# El instalador importa solo las funciones. El actualizador funciona por sí solo.
# Paleta ANSI de bash-tools. Se decide por flujo de salida.
message() {
    local mark color
    case $1 in
        error) mark='[x]'; color=31 ;;
        ok) mark='[*]'; color=32 ;;
        step) mark='[#]'; color=33 ;;
        warn) mark='[!]'; color=34 ;;
        info) mark='[o]'; color=35 ;;
        command) mark='[%]'; color=33 ;;
    esac
    shift
    if [[ -t 1 && -z ${NO_COLOR:-} && ${TERM:-} != dumb ]]; then
        printf '\033[1;%sm%s\033[0m \033[1;37m%s\033[0m\n' "$color" "$mark" "$*"
    else
        printf '%s %s\n' "$mark" "$*"
    fi
}

detect_system() {
    distro=unknown
    distro_like=''
    wsl=0
    virtualization=unknown
    if [[ $(uname -s) == Darwin ]]; then
        distro=darwin
    elif [[ -r /etc/os-release ]]; then
        distro=$(sed -n 's/^ID=//p' /etc/os-release | tr -d "\"'")
        distro_like=$(sed -n 's/^ID_LIKE=//p' /etc/os-release | tr -d "\"'")
    fi
    if [[ -n ${WSL_DISTRO_NAME:-} ]] || grep -qi microsoft /proc/version 2>/dev/null; then wsl=1; fi
    if (( wsl )); then
        virtualization=wsl
        if [[ -d /mnt/wslg ]]; then virtualization=wslg; fi
    elif command -v systemd-detect-virt >/dev/null; then
        virtualization=$(systemd-detect-virt --vm 2>/dev/null || true)
    fi
}

choose_manager() {
    local base=$distro
    case $base in
        debian|ubuntu|kali|linuxmint|parrot|arch|fedora|darwin) ;;
        *)
            case " ${distro_like:-} " in
                *' debian '*|*' ubuntu '*) base=debian ;;
                *' arch '*) base=arch ;;
                *' fedora '*|*' rhel '*) base=fedora ;;
            esac ;;
    esac
    case $base in
        debian|ubuntu|kali|linuxmint|parrot)
            family=apt
            manager=apt
            if ! command -v apt >/dev/null; then manager=apt-get; fi ;;
        fedora)
            family=fedora
            manager=dnf
            if ! command -v dnf >/dev/null; then manager=yum; fi ;;
        arch) family=arch; manager=pacman ;;
        darwin) family=brew; manager=brew ;;
        *) family=unknown; manager=unknown ;;
    esac
}

update_step() {
    message command "$*"
    if (( apply )); then "$@"; fi
}

recommend_restart() {
    if (( wsl )); then
        message warn 'Se recomienda guardar el trabajo y reiniciar la distribución WSL después de actualizar.'
    elif [[ -f /run/reboot-required ]]; then
        message warn 'El sistema indica que es necesario reiniciar la máquina. Guarda tu trabajo.'
    else
        message warn 'Se recomienda reiniciar la máquina después de actualizar. No se reiniciará automáticamente.'
    fi
}

# La instalación solo necesita actualizar. Reparación y limpieza son tareas independientes.
before_install() {
    local apply=$apply
    if [[ -n ${DOTFILES_STAGE:-} ]]; then apply=0; fi
    message step 'Actualización previa del sistema'
    case $manager in
        apt) update_step sudo apt update -o APT::Update::Error-Mode=any; update_step sudo apt full-upgrade ;;
        apt-get) update_step sudo apt-get update -o APT::Update::Error-Mode=any; update_step sudo apt-get dist-upgrade ;;
        dnf) update_step sudo dnf upgrade --refresh ;;
        yum) update_step sudo yum update ;;
        pacman) update_step sudo pacman -Syu ;;
        brew|unknown)
            if [[ $manager == brew ]]; then
                message warn 'Actualiza macOS desde Ajustes del Sistema > General > Actualización de software.'
            else
                message warn 'Actualiza el sistema con el gestor de tu distribución.'
            fi
            if (( apply && !system_updated )); then
                message error 'Tras actualizar el sistema manualmente, vuelve a ejecutar con --system-updated.' >&2
                return 1
            fi
            if [[ $manager == brew ]]; then update_step brew update; update_step brew upgrade; fi ;;
    esac
    recommend_restart
}

update_plan() {
    case $manager in
        apt|apt-get)
            update_step "$manager" update
            update_step dpkg --configure -a
            update_step "$manager" --fix-broken install
            if [[ $manager == apt ]]; then
                update_step apt full-upgrade
            else
                update_step apt-get dist-upgrade
            fi
            update_step "$manager" autoremove
            update_step "$manager" autoclean ;;
        dnf)
            update_step dnf upgrade --refresh
            update_step dnf autoremove
            update_step dnf clean packages ;;
        yum)
            update_step yum update
            update_step yum clean packages ;;
        pacman)
            update_step pacman -Syu
            update_step pacman -Sc ;;
        brew)
            update_step brew update
            update_step brew upgrade
            update_step brew autoremove
            update_step brew cleanup ;;
        *) message error "Sistema sin soporte: $distro" >&2; return 1 ;;
    esac
    if [[ $manager != brew ]] && command -v updatedb >/dev/null; then update_step updatedb; fi
}

update_main() {
    local apply=0
    if (( $# > 1 )); then message error 'Se admite una sola opción' >&2; return 2; fi
    case ${1:---dry-run} in
        --apply) apply=1 ;;
        --dry-run) ;;
        -h|--help) message info 'sys-update.sh [--dry-run | --apply]'; return 0 ;;
        *) message error 'Opción inválida. Usa --help.' >&2; return 2 ;;
    esac
    if (( EUID == 0 )); then export PATH=/usr/sbin:/usr/bin:/sbin:/bin; fi
    detect_system
    choose_manager
    message info "Sistema: $distro | Gestor: $manager | WSL: $wsl"
    if [[ $manager == unknown ]] || ! command -v "$manager" >/dev/null; then
        message error 'No se encontró un gestor compatible.' >&2
        return 1
    fi
    if (( apply )); then
        if [[ $manager == brew && $EUID == 0 ]]; then
            message error 'Ejecuta Homebrew sin sudo.' >&2
            return 1
        elif [[ $manager != brew && $EUID != 0 ]]; then
            message error 'En Linux usa sudo para aplicar el plan.' >&2
            return 1
        fi
    else
        message warn 'Simulación. Revisa las operaciones antes de usar --apply.'
    fi
    update_plan
    if (( apply )); then message ok 'Actualización completada'; recommend_restart; fi
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    set -euo pipefail
    trap 'message error "Actualización interrumpida en la línea $LINENO" >&2' ERR
    update_main "$@"
fi
