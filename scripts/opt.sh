# Solo la creación inicial del directorio privado requiere privilegios.
opt_base=${DOTFILES_STAGE:-}/opt/dotfiles
opt_dir=$opt_base/$UID
if [[ -n ${DOTFILES_STAGE:-} ]]; then
    [[ $DOTFILES_STAGE == /* && $DOTFILES_STAGE != / && $HOME == "$DOTFILES_STAGE/"* ]] || die 'El HOME de pruebas debe estar dentro de DOTFILES_STAGE'
    if (( apply && packages_requested )); then die 'Se bloquean los paquetes en modo de pruebas'; fi
fi

validate_opt() {
    local dir owner permissions
    for dir in "${opt_base%/*}" "$opt_base" "$opt_dir"; do
        [[ ! -L $dir ]] || die "No se aceptan enlaces en $dir"
        [[ -e $dir ]] || continue
        [[ -d $dir ]] || die "No es directorio: $dir"
        if [[ $dir == "$opt_dir" ]]; then
            [[ -O $dir ]] || die "El directorio pertenece a otra cuenta: $dir"
        elif [[ -z ${DOTFILES_STAGE:-} ]]; then
            if [[ $distro == darwin ]]; then
                read -r owner permissions < <(stat -f '%u %Lp' "$dir")
            else
                read -r owner permissions < <(stat -c '%u %a' "$dir")
            fi
            [[ $owner == 0 ]] && (( (8#$permissions & 0022) == 0 )) || die "Revisa propietario y permisos de $dir. Se requiere root sin escritura de grupo ni pública."
        fi
    done
}
prepare_opt() {
    validate_opt
    if [[ -n ${DOTFILES_STAGE:-} ]]; then
        mkdir -p "$opt_dir"
    elif [[ ! -d $opt_dir ]]; then
        if [[ ! -d /opt ]]; then sudo install -d -m 755 /opt; fi
        if [[ ! -d $opt_base ]]; then sudo install -d -m 755 "$opt_base"; fi
        validate_opt
        sudo install -d -m 700 -o "$UID" "$opt_dir"
    fi
    validate_opt
    chmod 700 "$opt_dir"
}
