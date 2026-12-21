# Los perfiles se combinan sin repetir paquetes.
select_packages() {
    local group pkg list
    local -a catalogs=(minimal)
    choose_manager
    packages=()
    for group in $groups; do
        if [[ $group != minimal ]]; then catalogs+=("$group"); fi
    done
    if [[ $shells != bash ]]; then catalogs+=(zsh); fi
    if [[ $family == apt ]]; then
        if [[ $distro == kali && " $groups " == *' cybersecurity '* ]]; then
            catalogs+=(kali)
            if [[ " $groups " == *' desktop '* ]]; then catalogs+=(kali-desktop); fi
        fi
        if [[ ${wsl:-0} == 1 && ${profile:-} == full ]]; then catalogs+=(wsl); fi
        if [[ ${wsl:-0} == 0 && " $groups " == *' developer '* ]]; then catalogs+=(containers); fi
        if [[ ${virtualization:-} == vmware && ${profile:-} == full ]]; then catalogs+=(vmware); fi
    fi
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
    [[ $manager != unknown ]] || die 'Distribución sin catálogo de paquetes'
    message step "Paquetes ($manager): ${packages[*]}"
    if (( !apply )); then return; fi
    command -v "$manager" >/dev/null || die "Falta $manager"
    case $manager in
        apt|apt-get)
            available_apt_packages
            sudo "$manager" install "${packages[@]}" ;;
        pacman) sudo pacman -S --needed "${packages[@]}" ;;
        dnf|yum) sudo "$manager" install "${packages[@]}" ;;
        brew) brew install "${packages[@]}" ;;
    esac
}
