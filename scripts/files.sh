# Inventario cerrado. Nunca se leen rutas de destino de un respaldo.
inventory() {
    files=(.bashrc .zshrc .p10k.zsh .nanorc .vimrc .Xdefaults
        .config/htop/htoprc .config/starship.toml
        .config/kitty/color.ini .config/kitty/kitty.conf
        opt/dotfiles/init.sh opt/dotfiles/aliases.sh opt/dotfiles/functions.sh
        opt/dotfiles/prompt.sh opt/dotfiles/profile.bash opt/dotfiles/profile.zsh
        opt/bin/sys-update.sh opt/bin/fnm opt/dotfiles/current opt/dotfiles/tools .config/nvim
        .local/share/fonts/DotfilesFiraCode Library/Fonts/DotfilesFiraCode
        .config/dotfiles/init.sh .config/dotfiles/aliases.sh
        .config/dotfiles/functions.sh .config/dotfiles/prompt.sh
        .config/dotfiles/settings.example .config/dotfiles/bash.prompt
        .config/dotfiles/zsh.prompt)
}
selected() {
    case $1 in
        opt/dotfiles/current) (( extras )) ;;
        opt/dotfiles/tools) (( tools )) ;;
        opt/bin/fnm) (( fnm_only )) ;;
        .config/nvim) [[ $extras == 1 && " $groups " == *' developer '* ]] ;;
        .local/share/fonts/DotfilesFiraCode) [[ $extras == 1 && $distro != darwin && " $groups " == *' desktop '* ]] ;;
        Library/Fonts/DotfilesFiraCode) [[ $extras == 1 && $distro == darwin && " $groups " == *' desktop '* ]] ;;
        .bashrc|opt/dotfiles/profile.bash) [[ $shells != zsh ]] ;;
        .zshrc|.p10k.zsh|opt/dotfiles/profile.zsh) [[ $shells != bash ]] ;;
        .config/dotfiles/*.sh) recorded "$state/base/$1" && exists "$HOME/$1" ;;
        .Xdefaults) [[ $distro != darwin && " $groups " == *' desktop '* ]] ;;
        .config/kitty/*) [[ " $groups " == *' desktop '* ]] ;;
        *.prompt) [[ -n $prompt && ( $shells == both || $1 == */"$shells".prompt ) ]] ;;
        *) return 0 ;;
    esac
}
destination() {
    case $1 in
        opt/dotfiles/*) dest=$opt_dir/${1#opt/dotfiles/} ;;
        opt/bin/*) dest=$opt_dir/bin/${1##*/} ;;
        *) dest=$HOME/$1 ;;
    esac
}
file_source() {
    case $1 in
        opt/*) src=$repo/$1 ;;
        .config/*) src=$repo/${1#.} ;;
        *) src=$repo/home/${1#.} ;;
    esac
}
check_parent() {
    local parent=${1%/*} limit=$HOME
    if [[ $1 == "$opt_dir/"* ]]; then limit=$opt_dir; fi
    while [[ $parent != "$limit" ]]; do
        [[ ! -L $parent && ( ! -e $parent || -d $parent ) ]] || die "Directorio no válido: $parent"
        parent=${parent%/*}
        [[ -n $parent ]] || die 'Ruta fuera de HOME'
    done
}
exists() { [[ -e $1 || -L $1 ]]; }
record() {
    local prefix=$1 target=$2
    mkdir -p "${prefix%/*}"
    if exists "$target"; then
        cp -pP "$target" "$prefix.file"
    else
        : > "$prefix.absent"
    fi
}
recorded() { exists "$1.file" || [[ -f $1.absent ]]; }
matches() {
    if [[ -L $1 || -L $2 ]]; then
        [[ -L $1 && -L $2 && $(readlink "$1") == "$(readlink "$2")" ]]
    else
        [[ -f $1 && -f $2 ]] && cmp -s "$1" "$2"
    fi
}
# Se prepara el reemplazo junto al destino. Nunca se escribe a través de un enlace.
replace_file() {
    local dest=$1 source=$2 kind=$3 temp
    mkdir -p "${dest%/*}"
    temp=$(mktemp -d "${dest%/*}/.dotfiles.XXXXXX")
    case $kind in
        link) ln -s "$source" "$temp/new" ;;
        prompt) printf '%s\n' "$prompt" > "$temp/new" ;;
        copy) cp -pP "$source" "$temp/new" ;;
    esac
    if [[ -L $dest && -d $dest ]]; then
        if [[ $distro == darwin ]]; then mv -fh "$temp/new" "$dest"
        else mv -fT "$temp/new" "$dest"; fi
    else
        mv -f "$temp/new" "$dest"
    fi
    rmdir "$temp"
}
release_lock() {
    rmdir "$state/lock"
}
check_zsh_mathfunc() {
    if ! command -v zsh >/dev/null; then
        message warn 'Falta Zsh. No se pudo comprobar zsh/mathfunc.'
        return 0
    fi
    if zsh -f -c 'zmodload zsh/mathfunc'; then
        message ok 'zsh/mathfunc disponible para nuevas sesiones de Zsh'
        return 0
    fi
    message warn 'Falla zsh/mathfunc sin Powerlevel10k. Consulta Errores.md (Prompt y fuentes).'
    [[ $family == apt ]] || return 0
    if command -v apt >/dev/null; then
        apt policy libc6 zsh zsh-common || message warn 'No se pudieron consultar las versiones de APT'
    elif command -v apt-cache >/dev/null; then
        apt-cache policy libc6 zsh zsh-common || message warn 'No se pudieron consultar las versiones de APT'
    fi
    if command -v dpkg >/dev/null; then
        message step 'dpkg --audit'
        dpkg --audit || message warn 'No se pudo completar la auditoría de dpkg'
    fi
    return 0
}
manage_files() {
    local rel dest src kind prefix previous='' backup selection warnings=0 tool method
    local -a changes links=()
    local release='' tools_release='' z=0 desktop=0 developer=0 refresh_fonts=0
    if [[ $shells != bash ]]; then z=1; fi
    if [[ " $groups " == *' desktop '* ]]; then desktop=1; fi
    if [[ " $groups " == *' developer '* ]]; then developer=1; fi
    changes=()
    inventory
    check_parent "$state/selection"
    selection="$profile::$shells:$mode:$prompt:$force_wsl"
    if [[ $action == restore ]]; then
        if [[ -z $snapshot ]]; then
            if [[ -f $state/latest ]]; then read -r snapshot < "$state/latest"; fi
        fi
        [[ $snapshot =~ ^[0-9]{8}-[0-9]{6}-[[:alnum:]]+$ ]] || die 'Respaldo inválido o inexistente'
        previous=$state/backups/$snapshot
        [[ ! -L $previous && -f $previous/complete ]] || die 'Respaldo incompleto'
        message info "Restaurar $snapshot"
    elif [[ $action == uninstall ]]; then
        previous=$state/base
    fi
    if [[ $action == doctor ]]; then
        message info "Entorno: $virtualization | Shell de inicio: ${SHELL:-desconocida}"
        if [[ -L $opt_dir/tools ]]; then
            for tool in colors.sh docker-purge.sh proc-mon.sh; do
                if [[ ! -x $opt_dir/tools/bin/$tool ]]; then message warn "Falta bash-tools: $tool"; fi
            done
        fi
        if [[ $virtualization == oracle ]]; then message info 'VirtualBox: consulta Errores.md para Guest Additions'; fi
        for tool in bash zsh starship fzf fnm node npm pnpm nvim bat lsd "$manager" dircolors nmcli; do
            if [[ -x $opt_dir/current/bin/$tool || -x $opt_dir/bin/$tool ]] || command -v "$tool" >/dev/null; then
                message ok "$tool"
            elif [[ $tool == bat ]] && command -v batcat >/dev/null; then
                message ok batcat
            else
                message warn "Opcional o ausente: $tool"
            fi
        done
        if (( desktop )) && command -v fc-list >/dev/null; then
            if fc-list : family | grep -F 'FiraCode Nerd Font Mono' >/dev/null; then
                message ok 'FiraCode Nerd Font Mono'
            else message warn 'Falta FiraCode Nerd Font Mono'; fi
        fi
        if [[ -r $opt_dir/current/versions.json ]]; then
            message info "Versiones externas: $opt_dir/current/versions.json"
        fi
        if [[ $family == apt ]] && command -v dpkg-query >/dev/null; then
            for tool in "${packages[@]}"; do
                if [[ $(dpkg-query -W -f='${db:Status-Status}' "$tool" 2>/dev/null || true) != installed ]]; then
                    if [[ $tool == dnsutils && $(dpkg-query -W -f='${db:Status-Status}' bind9-dnsutils 2>/dev/null || true) == installed ]]; then continue; fi
                    message warn "Paquete del perfil ausente en dpkg: $tool"
                fi
            done
        fi
        if (( z )); then
            check_zsh_mathfunc
            [[ -r $opt_dir/current/powerlevel10k/powerlevel10k.zsh-theme || -r $HOME/powerlevel10k/powerlevel10k.zsh-theme ]] || message warn 'Powerlevel10k ausente'
            for tool in sudo.plugin.zsh git.plugin.zsh; do
                [[ -r $opt_dir/current/plugins/$tool ]] || message warn "Falta $tool"
            done
        fi
    fi
    for rel in "${files[@]}"; do
        destination "$rel"
        check_parent "$dest"
        case $rel in
            opt/dotfiles/current|opt/dotfiles/tools|.config/nvim|*/DotfilesFiraCode)
                if exists "$dest" && ! recorded "$state/base/$rel"; then
                    if [[ -n $previous ]] && recorded "$previous/$rel"; then die "Destino ajeno: $dest"; fi
                    if selected "$rel"; then message warn "Se conserva la ruta existente: $dest"; fi
                    continue
                fi
                [[ ! -e $dest || -L $dest ]] || die "Se esperaba un enlace: $dest" ;;
            *) [[ ! -d $dest && ( ! -e $dest || -f $dest ) ]] || die "Destino especial: $dest" ;;
        esac
        if [[ -n $previous ]]; then
            if ! recorded "$previous/$rel"; then
                if [[ $action == restore ]] && recorded "$state/base/$rel"; then
                    die "El respaldo no cubre $rel. Desinstala antes de restaurar otro perfil."
                fi
                continue
            fi
        else
            selected "$rel" || continue
            case $rel in
                opt/bin/fnm)
                    kind=change
                    if [[ -x $dest && ( $action == doctor || $action == status ) ]]; then kind=ok; fi ;;
                .config/nvim)
                    kind=change
                    if [[ ( $action == doctor || $action == status ) && -L $dest && -s $dest/init.lua &&
                        -L $opt_dir/current && $(readlink "$dest") == "$(readlink "$opt_dir/current")/nvim" ]]; then kind=ok; fi ;;
                opt/dotfiles/current|opt/dotfiles/tools|*/DotfilesFiraCode)
                    kind=change
                    if [[ -d $dest && ( $action == doctor || $action == status ) ]]; then kind=ok; fi ;;
                .config/dotfiles/*.sh) kind=retire ;;
                *.prompt) [[ ! -L $dest && -f $dest && $(<"$dest") == "$prompt" ]] && kind=ok || kind=change ;;
                *)
                    file_source "$rel"
                    [[ -f $src && ! -L $src ]] || die "Falta el archivo regular $src"
                    kind=change
                    if [[ $mode == link && $rel != opt/* ]]; then
                        if [[ -L $dest && $(readlink "$dest") == "$src" ]]; then kind=ok; fi
                    elif matches "$dest" "$src"; then kind=ok; fi
                    if [[ $rel == opt/bin/* && ! -x $dest ]]; then kind=change; fi ;;
            esac
            if [[ $action == doctor || $action == status ]]; then
                if [[ $kind == ok ]]; then
                    message ok "$dest"
                else
                    message warn "Pendiente: $dest"
                    warnings=1
                fi
                continue
            fi
            if [[ $kind == ok && $action != backup ]]; then continue; fi
        fi
        if [[ $action == install || $action == update ]]; then
            case $rel in
                opt/bin/fnm|opt/dotfiles/current|opt/dotfiles/tools|.config/nvim|*/DotfilesFiraCode)
                    links+=("$rel")
                    continue ;;
                opt/*|*.prompt|.config/dotfiles/*.sh) ;;
                *)
                    if [[ $mode == link ]]; then
                        links+=("$rel")
                        continue
                    fi ;;
            esac
        fi
        changes+=("$rel")
    done
    if [[ $action == doctor || $action == status ]]; then return "$warnings"; fi
    if (( apply )); then
        prepare_opt
        mkdir -p "$state/backups"
        mkdir "$state/lock" || die 'Hay otra operación o un bloqueo anterior'
        trap release_lock EXIT
        exec 2> >(tee -a "$state/errors.log" >&2)
    fi
    if (( packages_requested )); then install_packages; fi
    if (( z )) && [[ $action == install || $action == update ]]; then
        message step 'Comprobar zsh/mathfunc y diagnosticar posibles errores de carga'
        if (( apply )); then check_zsh_mathfunc; fi
    fi
    if (( tools )) && [[ $action == install || $action == update ]]; then
        message step 'bash-tools: colors.sh, docker-purge.sh y proc-mon.sh'
        if (( apply )); then
            command -v python3 >/dev/null || die 'bash-tools requiere Python 3'
            tools_release=$(python3 -I -B "$repo/scripts/extras.py" "$opt_dir/releases" --bash-tools)
            [[ $tools_release == "$opt_dir/releases/"* ]] || die 'Ruta de bash-tools inválida'
            for tool in colors.sh docker-purge.sh proc-mon.sh; do
                [[ -x $tools_release/bin/$tool ]] || die "Falta $tool en bash-tools"
            done
        fi
    fi
    if [[ $fnm_only == 1 && ( $action == install || $action == update ) ]]; then
        message step 'Descargar fnm sin activar los demás extras'
        if (( apply )); then
            release=$(python3 -I -B "$repo/scripts/extras.py" "$opt_dir/releases" 0 0 0 0 1)
            [[ $release == "$opt_dir/releases/"* && -x $release/bin/fnm ]] || die 'Falta el binario de fnm'
        fi
    fi
    if [[ $extras == 1 && ( $action == install || $action == update ) ]]; then
        message step "Últimas versiones: fzf, Starship | Powerlevel10k y plugins=$z | fnm y NvChad=$developer | FiraCode=$desktop | pip2=$legacy"
        if (( apply )); then
            [[ ! -e $opt_dir/current || -L $opt_dir/current ]] || die 'Ruta current ocupada'
            command -v python3 >/dev/null || die 'Los extras requieren Python 3'
            if (( legacy )) && ! command -v python2.7 >/dev/null; then
                message warn 'pip2 requiere Python 2.7. Se preparará el lanzador, pero faltará el intérprete.'
            fi
            release=$(python3 -I -B "$repo/scripts/extras.py" "$opt_dir/releases" "$z" "$desktop" "$developer" "$legacy")
            [[ $release == "$opt_dir/releases/"* && -f $release/versions.json ]] || die 'Versión incompleta'
            if (( developer )); then
                [[ -s $release/nvim/init.lua && ! -L $release/nvim && ! -L $release/nvim/init.lua ]] || die "NvChad incompleto en $release"
                [[ -s $release/starter.json && ! -L $release/starter.json ]] || die "Falta starter.json en $release"
                system_release=$release
            fi
        fi
    fi
    if [[ $family != unknown && ( $action == install || $action == update ) && ( $fnm_only == 1 || $extras == 1 ) ]]; then
        message step 'fnm → Node.js LTS con npm → pnpm global para esa versión'
        if (( apply )) && [[ -z ${DOTFILES_STAGE:-} ]]; then install_node_tools "$release/bin/fnm"; fi
    fi
    changes+=("${links[@]}")
    for rel in "${changes[@]}"; do
        destination "$rel"
        message step "$action $dest"
    done
    if [[ ${#changes[@]} == 0 && $action != backup && $action != uninstall && $action != restore && -f $state/selection && $(<"$state/selection") == "$selection" ]]; then
        message ok 'Sin cambios'
        return 0
    fi
    if (( !apply )); then message warn 'Simulación. Usa --apply para confirmar.'; return 0; fi
    backup=$(mktemp -d "$state/backups/$(date +%Y%m%d-%H%M%S)-XXXXXXXX")
    message info "Respaldo: $backup"
    if [[ -f $state/selection ]]; then cp "$state/selection" "$backup/selection"; fi
    if [[ -d $state/base ]]; then cp -RP "$state/base" "$backup/base"; fi
    for rel in "${files[@]}"; do
        destination "$rel"
        if [[ -d $dest && ! -L $dest ]]; then continue; fi
        if [[ -L $dest ]] && ! recorded "$state/base/$rel" && [[ $rel == .config/nvim || $rel == */DotfilesFiraCode || $rel == opt/dotfiles/current || $rel == opt/dotfiles/tools ]]; then continue; fi
        if selected "$rel" || recorded "$state/base/$rel" || { [[ -n $previous ]] && recorded "$previous/$rel"; }; then
            record "$backup/$rel" "$dest"
        fi
    done
    : > "$backup/complete"
    printf '%s\n' "${backup##*/}" > "$state/latest"
    if [[ $action == backup ]]; then return 0; fi
    for rel in "${changes[@]}"; do
        destination "$rel"
        if [[ $rel == */DotfilesFiraCode ]]; then refresh_fonts=1; fi
        if [[ -n $previous ]]; then
            prefix=$previous/$rel
            if [[ -f $prefix.absent ]]; then
                if exists "$dest"; then rm -f "$dest"; fi
            else
                replace_file "$dest" "$prefix.file" copy
            fi
        else
            if ! recorded "$state/base/$rel"; then record "$state/base/$rel" "$dest"; fi
            case $rel in
                opt/bin/fnm) replace_file "$dest" "$release/bin/fnm" link ;;
                opt/dotfiles/current) replace_file "$dest" "$release" link ;;
                opt/dotfiles/tools) replace_file "$dest" "$tools_release" link ;;
                .config/nvim) replace_file "$dest" "$release/nvim" link ;;
                */DotfilesFiraCode) replace_file "$dest" "$release/fonts" link ;;
                *.prompt) replace_file "$dest" '' prompt ;;
                .config/dotfiles/*.sh) rm -f "$dest" ;;
                *)
                    file_source "$rel"
                    method=$mode
                    if [[ $rel == opt/* ]]; then method=copy; fi
                    replace_file "$dest" "$src" "$method"
                    if [[ $rel == opt/bin/* ]]; then chmod 700 "$dest"; fi ;;
            esac
        fi
    done
    if [[ -n $previous ]]; then
        if [[ -d $state/base ]]; then mv "$state/base" "$backup/retired"; fi
        rm -f "$state/selection"
        if [[ $action == restore ]]; then
            if [[ -d $previous/base ]]; then cp -RP "$previous/base" "$state/base"; fi
            if [[ -f $previous/selection ]]; then cp "$previous/selection" "$state/selection"; fi
        fi
    else
        printf '%s\n' "$selection" > "$state/selection"
        printf '%s\n' "$repo" > "$state/repository"
    fi
    if (( refresh_fonts )) && [[ -z ${DOTFILES_STAGE:-} && $distro != darwin ]] && command -v fc-cache >/dev/null; then
        fc-cache -f "$HOME/.local/share/fonts" || message warn 'Revisa la caché de fuentes'
    fi
    message ok 'Operación completada'
}
