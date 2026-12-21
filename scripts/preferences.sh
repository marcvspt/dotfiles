# Opciones explícitas de instalación. No se repiten al actualizar o restaurar.
validate_preferences() {
    [[ -n $browser_choice$vi_choice$account_groups ]] || return 0
    [[ $action == install ]] || die 'Selecciona preferencias solo durante la instalación'
    if (( apply )) && [[ -n ${DOTFILES_STAGE:-} ]]; then die 'No se modifica el sistema en pruebas'; fi
    [[ -z $browser_choice || $browser_choice == librewolf ]] || die 'Navegador admitido: librewolf'
    [[ -z $vi_choice || $vi_choice == nvim ]] || die 'Alternativa de vi admitida: nvim'
    if [[ -n $browser_choice$vi_choice && $family != apt ]]; then
        die 'Las alternativas de sistema requieren una distribución de la familia APT'
    fi
    if [[ -n $account_groups ]]; then
        [[ $distro != darwin ]] || die 'La gestión de grupos requiere Linux'
        [[ $account_groups =~ ^(docker|tcpdump|wireshark|www-data)(,(docker|tcpdump|wireshark|www-data))*$ ]] || die 'Lista de grupos inválida'
        if [[ ,$account_groups, == *,docker,* ]]; then
            message warn 'El grupo docker concede privilegios equivalentes a root.'
        fi
    fi
}

choose_alternative() {
    local name=$1 binary=$2 entries
    message step "Alternativa del sistema: $name → $binary"
    if [[ ! -x $binary || ! -f $binary ]]; then
        message warn "Se omitirá si falta $binary después de instalar los paquetes"
        return 0
    fi
    if (( !apply )); then return 0; fi
    entries=$(update-alternatives --list "$name" 2>/dev/null || true)
    if ! grep -Fxq "$binary" <<< "$entries"; then
        sudo update-alternatives --install "/usr/bin/$name" "$name" "$binary" 100
    fi
    sudo update-alternatives --set "$name" "$binary"
}

apply_preferences() {
    local user memberships group pending=''
    local -a requested
    if [[ -n $browser_choice ]]; then choose_alternative x-www-browser /usr/bin/librewolf; fi
    if [[ -n $vi_choice ]]; then choose_alternative vi /usr/bin/nvim; fi
    [[ -n $account_groups ]] || return 0
    user=$(id -un)
    message step "Grupos solicitados para $user: $account_groups"
    if (( !apply )); then return 0; fi
    memberships=$(id -nG "$user")
    IFS=, read -r -a requested <<< "$account_groups"
    for group in "${requested[@]}"; do
        if [[ " $memberships " == *" $group "* || ,$pending, == *,$group,* ]]; then continue; fi
        if ! getent group "$group" >/dev/null; then
            message warn "Grupo inexistente, se omite: $group"
            continue
        fi
        pending=${pending:+$pending,}$group
    done
    if [[ -n $pending ]]; then
        sudo usermod -aG "$pending" "$user"
        message ok 'Cierra la sesión y vuelve a entrar para activar los grupos.'
    fi
}
