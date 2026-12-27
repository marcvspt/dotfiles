# Los catálogos son capas. La misma selección controla archivos y extras.
select_profile() {
    case $profile in
        standard|server|cyber) ;;
        *) die 'Perfiles disponibles: standard, server y cyber' ;;
    esac
    groups='server developer'
    if [[ $profile != server && $wsl == 0 ]]; then groups+=' desktop'; fi
}

select_packages() {
    local group pkg list
    local -a catalogs=()
    choose_manager
    select_profile
    packages=()
    casks=()
    formulae=()
    catalogs=(server)
    if [[ " $groups " == *' desktop '* ]]; then catalogs+=(standard); fi
    if [[ $profile == cyber ]]; then
        catalogs+=(cyber)
        if (( !wsl )); then catalogs+=(ui); fi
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
            if [[ $family == brew ]]; then
                case $group in
                    standard|ui) casks+=("$pkg") ;;
                    *) formulae+=("$pkg") ;;
                esac
            fi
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

# DNF y Yum incluyen la arquitectura en la primera columna de la lista.
available_rpm_packages() {
    local names pkg
    local -a available=() missing=()
    names=$(sudo "$manager" -q list | awk -v wanted="${packages[*]}" '
        BEGIN { n = split(wanted, p); for (i = 1; i <= n; i++) keep[p[i]] = 1 }
        { sub(/\.[^.]+$/, "", $1); if ($1 in keep) print $1 }
    ') || die "Error consultando $manager"
    for pkg in "${packages[@]}"; do
        if grep -Fxq "$pkg" <<< "$names"; then available+=("$pkg")
        else missing+=("$pkg"); fi
    done
    (( ${#available[@]} )) || die "No se encontraron paquetes del perfil en $manager"
    if (( ${#missing[@]} )); then
        message warn "Sin candidato en $manager, se omiten: ${missing[*]}" >&2
    fi
    packages=("${available[@]}")
}

install_packages() {
    local assume_yes=1
    local -a flags=()
    [[ $manager != unknown ]] || die 'Distribución sin catálogo de paquetes'
    if [[ $family == apt && ( $profile == server || $wsl == 1 ) ]]; then
        flags+=(--no-install-recommends)
        message info 'APT sin escritorio: --no-install-recommends'
    fi
    message step "Paquetes ($manager)"
    if (( apply )); then
        command -v "$manager" >/dev/null || die "Falta $manager"
    fi
    case $manager in
        apt|apt-get)
            if (( apply )); then available_apt_packages; fi
            debian_step sudo "$manager" install "${flags[@]}" "${packages[@]}" ;;
        pacman) update_step sudo pacman -S --needed --noconfirm "${packages[@]}" ;;
        dnf|yum)
            if (( apply )); then available_rpm_packages; fi
            update_step sudo "$manager" install -y "${packages[@]}" ;;
        brew)
            update_step brew install --formula "${formulae[@]}"
            if (( ${#casks[@]} )); then update_step brew install --cask "${casks[@]}"; fi ;;
    esac
}
