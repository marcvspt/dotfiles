# Los catálogos APT son capas. La misma selección controla archivos y extras.
apt_profile() {
    case $profile in
        standard|server|cyber) ;;
        *) die 'Perfiles APT disponibles: standard, server y cyber' ;;
    esac
    groups='server developer'
    if [[ $profile != server && $wsl == 0 ]]; then groups+=' desktop'; fi
}

select_packages() {
    local group pkg list
    local -a catalogs=()
    choose_manager
    packages=()
    if [[ $family == apt ]]; then
        apt_profile
        catalogs=(server)
        if [[ " $groups " == *' desktop '* ]]; then catalogs+=(standard); fi
        if [[ $profile == cyber ]]; then
            catalogs+=(cyber)
            if (( !wsl )); then catalogs+=(ui); fi
        fi
    else
        catalogs=(minimal)
        for group in $groups; do
            if [[ $group != minimal ]]; then catalogs+=("$group"); fi
        done
    fi
    if [[ $shells != bash ]]; then catalogs+=(zsh); fi
    for group in "${catalogs[@]}"; do
        list=$repo/packages/$family/$group.txt
        if [[ ! -f $list ]]; then
            [[ $family == unknown ]] && continue
            die "Falta $list"
        fi
        while read -r pkg; do
            [[ $pkg =~ ^[a-zA-Z0-9.+@_-]+$ ]] || die "Paquete inválido en $list"
            case " ${packages[*]} " in *" $pkg "*) continue ;; esac
            packages+=("$pkg")
        done < "$list"
    done
}

# Consultar los índices actualizados sin añadir repositorios de terceros.
available_apt_packages() {
    local pkg policy candidate
    local -a available=() missing=()
    command -v apt-cache >/dev/null || die 'Falta apt-cache'
    for pkg in "${packages[@]}"; do
        policy=$(LC_ALL=C apt-cache policy "$pkg") || die "Error consultando $pkg"
        candidate=$(awk '$1 == "Candidate:" {print $2; exit}' <<< "$policy")
        if [[ $pkg == dnsutils && ( -z $candidate || $candidate == '(none)' ) ]]; then
            policy=$(LC_ALL=C apt-cache policy bind9-dnsutils) || die 'Error consultando bind9-dnsutils'
            candidate=$(awk '$1 == "Candidate:" {print $2; exit}' <<< "$policy")
            if [[ -n $candidate && $candidate != '(none)' ]]; then
                pkg=bind9-dnsutils
                message info 'Se usará bind9-dnsutils como proveedor de dnsutils'
            fi
        fi
        if [[ -n $candidate && $candidate != '(none)' ]]; then
            available+=("$pkg")
        else
            missing+=("$pkg")
        fi
    done
    if (( ${#missing[@]} )); then
        message warn "Sin candidato en APT, se omiten: ${missing[*]}" >&2
    fi
    (( ${#available[@]} )) || die 'No hay paquetes disponibles'
    packages=("${available[@]}")
}

install_packages() {
    local -a flags=()
    [[ $manager != unknown ]] || die 'Distribución sin catálogo de paquetes'
    if [[ $family == apt && ( $profile == server || $wsl == 1 ) ]]; then
        flags+=(--no-install-recommends)
        message info 'APT sin escritorio: --no-install-recommends'
    fi
    message step "Paquetes ($manager): ${packages[*]}"
    if (( !apply )); then return; fi
    command -v "$manager" >/dev/null || die "Falta $manager"
    case $manager in
        apt|apt-get)
            available_apt_packages
            sudo "$manager" install "${flags[@]}" "${packages[@]}" ;;
        pacman) sudo pacman -S --needed "${packages[@]}" ;;
        dnf|yum) sudo "$manager" install "${packages[@]}" ;;
        brew) brew install "${packages[@]}" ;;
    esac
}
