# Las operaciones de sistema se solicitan en cada ejecución.
manage_system() {
    local desktop=0
    if [[ $action == restore-system ]]; then
        message step "Restaurar respaldo del sistema $snapshot"
    else
        if [[ " $groups " == *' desktop '* ]]; then desktop=1; fi
        if (( help_files )); then message step 'Ayudas de texto: /opt/help/createcert y /opt/help/pscredential'; fi
        if (( root_config )); then
            message warn "Copias independientes para root: shell=$shells, escritorio=$desktop, módulos en /opt/dotfiles/0"
        fi
    fi
    if (( !apply )); then return 0; fi
    [[ -z ${DOTFILES_STAGE:-} ]] || die 'Operaciones de sistema bloqueadas en pruebas'
    [[ -x /usr/bin/python3 ]] || die 'Las copias de sistema requieren /usr/bin/python3'
    if [[ $action == restore-system ]]; then
        sudo /usr/bin/python3 -I -B "$repo/scripts/system.py" restore "$snapshot"
    else
        /usr/bin/python3 -I -B "$repo/scripts/system.py" collect "$help_files" "$root_config" "$shells" "$desktop" |
            sudo /usr/bin/python3 -I -B "$repo/scripts/system.py" apply
    fi
}
