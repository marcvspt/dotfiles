# Las operaciones de sistema se solicitan en cada ejecución.
manage_system() {
    local desktop=0 operation=apply bundle='' incomplete=0
    if [[ $action == restore-system ]]; then
        message step "Restaurar respaldo del sistema $snapshot"
    else
        if [[ " $groups " == *' desktop '* ]]; then desktop=1; fi
        if (( help_files )); then message step 'Ayudas de texto: /opt/help/createcert y /opt/help/pscredential'; fi
        if (( root_config )); then
            message warn "Enlaces a copias privadas de root: shell=$shells, escritorio=$desktop, módulos en /opt/dotfiles/0"
            if (( extras )); then
                bundle=${system_release:-$opt_dir/current}/starter.json
                message step 'Root: NvChad Starter y extras de Zsh y fuentes según la selección'
            fi
        fi
    fi
    if [[ $action == status || $action == doctor ]]; then
        if (( dry )); then
            message warn 'Simulación: se omite la comprobación con sudo.'
            return 0
        fi
        operation=check
        if [[ -n $bundle && ! -r $bundle ]]; then
            message warn 'Falta starter.json. Actualiza los extras con --root-config para comprobarlos.'
            bundle=''
            incomplete=1
        fi
    elif (( !apply )); then return 0; fi
    [[ -z ${DOTFILES_STAGE:-} ]] || die 'Operaciones de sistema bloqueadas en pruebas'
    [[ -x /usr/bin/python3 ]] || die 'Las copias de sistema requieren /usr/bin/python3'
    if [[ $action == restore-system ]]; then
        sudo /usr/bin/python3 -I -B "$repo/scripts/system.py" restore "$snapshot"
    else
        /usr/bin/python3 -I -B "$repo/scripts/system.py" collect "$help_files" "$root_config" "$shells" "$desktop" "$bundle" |
            sudo /usr/bin/python3 -I -B "$repo/scripts/system.py" "$operation" || return 1
        return "$incomplete"
    fi
}
