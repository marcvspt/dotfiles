setup() {
    export HOME="$BATS_TEST_TMPDIR/home with spaces"
    export DOTFILES_STAGE="$BATS_TEST_TMPDIR"
    mkdir -p "$HOME"
    cd "$BATS_TEST_DIRNAME/.."
    state=$HOME/.local/state/dotfiles
    unset WSL_DISTRO_NAME
}
@test "simulación sin efectos con el perfil standard de APT" {
    run bash install.sh --profile standard --dry-run --packages
    [ "$status" -eq 0 ]
    [[ $output == *neovim* && $output == *tmux* ]]
    [[ $output == *fnm*pnpm* ]]
    run bash install.sh --profile standard --dry-run --packages --no-extras
    [ "$status" -eq 0 ]
    [[ $output != *pnpm* ]]
    [ ! -e "$HOME/.local" ]
    [ ! -e "$HOME/.bashrc" ]
}
@test "rechaza parámetros ambiguos" {
    run bash install.sh --apply --dry-run
    [ "$status" -ne 0 ]
    run bash install.sh --restore ../otro --apply
    [ "$status" -ne 0 ]
    run bash install.sh --shell bash --prompt p10k
    [ "$status" -ne 0 ]
}
@test "instalación repetible y desinstalación con recuperación" {
    echo original > "$HOME/.bashrc"
    bash install.sh --apply
    bash install.sh --status
    [ -x "$DOTFILES_STAGE/opt/dotfiles/$UID/bin/sys-update.sh" ]
    [ -f "$DOTFILES_STAGE/opt/dotfiles/$UID/functions.sh" ]
    [ ! -e "$HOME/.config/dotfiles/init.sh" ]
    run bash install.sh --update --apply
    [ "$status" -eq 0 ]
    [[ $output == *'Sin cambios'* ]]
    bash install.sh --uninstall --apply
    grep -qx original "$HOME/.bashrc"
    [ ! -e "$HOME/.zshrc" ]
    bash install.sh --restore --apply
    bash install.sh --status
}
@test "conserva enlaces y preferencias locales" {
    echo original > "$HOME/other"
    ln -s other "$HOME/.bashrc"
    bash install.sh --mode link --shell bash --apply
    [ -L "$HOME/.bashrc" ]
    [ ! -e "$HOME/.zshrc" ]
    echo ENABLE_FZF=false > "$HOME/.config/dotfiles/settings.conf"
    bash install.sh --uninstall --apply
    [ "$(readlink "$HOME/.bashrc")" = other ]
    grep -qx original "$HOME/other"
    grep -qx ENABLE_FZF=false "$HOME/.config/dotfiles/settings.conf"
}
@test "restaura un respaldo manual por ID" {
    bash install.sh --apply
    echo local > "$HOME/.vimrc"
    bash install.sh --backup --apply
    snapshot=$(<"$state/latest")
    bash install.sh --update --apply
    bash install.sh --restore "$snapshot" --apply
    grep -qx local "$HOME/.vimrc"
}
@test "no atraviesa enlaces de directorio" {
    ln -s "$BATS_TEST_TMPDIR" "$HOME/.config"
    run bash install.sh --apply
    [ "$status" -ne 0 ]
    [ ! -e "$HOME/.bashrc" ]
}
@test "WSL excluye escritorio" {
    export WSL_DISTRO_NAME=Debian
    run bash install.sh --profile cyber --packages --dry-run
    [ "$status" -eq 0 ]
    [[ $output != *kitty* && $output != *xclip* && $output == *docker.io* ]]
}
@test "WSL explícito persiste y evita configurar aplicaciones de escritorio" {
    bash install.sh --profile standard --wsl --apply
    grep -qx 'standard::both:copy::1' "$state/selection"
    [ ! -e "$HOME/.Xdefaults" ]
    [ ! -e "$HOME/.config/kitty" ]
    run bash install.sh --update --packages --dry-run
    [ "$status" -eq 0 ]
    [[ $output == *--no-install-recommends* && $output != *xterm* ]]
}
@test "convierte perfiles guardados y rechaza los retirados en instalaciones nuevas" {
    mkdir -p "$state"
    echo 'full::both:copy:' > "$state/selection"
    run bash install.sh --update --dry-run --packages
    [ "$status" -eq 0 ]
    [[ $output == *cyber* && $output == *openvpn* ]]
    echo 'custom:developer,cybersecurity:both:copy:' > "$state/selection"
    run bash install.sh --update --dry-run --packages
    [ "$status" -eq 0 ]
    [[ $output == *'custom → cyber'* && $output == *pnpm* ]]
    echo 'minimal::both:copy:' > "$state/selection"
    run bash install.sh --update --dry-run --packages
    [ "$status" -eq 0 ]
    [[ $output == *'minimal → standard'* && $output != *openvpn* ]]
    run bash install.sh --profile full --dry-run
    [ "$status" -ne 0 ]
}
@test "preferencia de gestores y alternativas" {
    source opt/bin/sys-update.sh
    source scripts/packages.sh
    repo=$PWD
    profile=standard
    wsl=0
    shells=bash
    mkdir "$HOME/bin"
    for entry in apt apt-get dnf yum; do ln -s /bin/true "$HOME/bin/$entry"; done
    (
        PATH=$HOME/bin
        distro=debian
        select_packages
        [ "$manager" = apt ]
        distro=fedora
        select_packages
        [ "$manager" = dnf ]
    )
    rm "$HOME/bin/apt" "$HOME/bin/dnf"
    (
        PATH=$HOME/bin
        distro=ubuntu
        select_packages
        [ "$manager" = apt-get ]
        distro=fedora
        select_packages
        [ "$manager" = yum ]
    )
}
@test "mathfunc solo consulta APT y dpkg si falla el módulo en la familia apt" {
    source scripts/files.sh
    message() { echo "$2"; }
    zsh() { [[ $* == '-f -c zmodload zsh/mathfunc' ]] && return "$result"; return 2; }
    apt() { echo "apt $*"; }
    dpkg() { echo "dpkg simulado $*"; }
    family=apt
    result=1
    run check_zsh_mathfunc
    [ "$status" -eq 0 ]
    [[ $output == *'apt policy libc6 zsh zsh-common'*'dpkg simulado --audit'* ]]
    family=arch
    run check_zsh_mathfunc
    [[ $output == *'Falla zsh/mathfunc'* && $output != *'apt policy'* && $output != *dpkg* ]]
    family=apt
    result=0
    run check_zsh_mathfunc
    [[ $output == *'zsh/mathfunc disponible'* && $output != *'apt policy'* && $output != *dpkg* ]]
}

@test "Powerlevel10k omite solo el inicio instantáneo si falla zsh/mathfunc" {
    export XDG_CACHE_HOME="$HOME/.cache" USER=fixture
    mkdir -p "$HOME/powerlevel10k" "$XDG_CACHE_HOME"
    echo p10k > "$HOME/zsh.prompt"
    echo 'loaded+=cache' > "$XDG_CACHE_HOME/p10k-instant-prompt-fixture.zsh"
    echo 'loaded+=theme' > "$HOME/powerlevel10k/powerlevel10k.zsh-theme"
    echo 'loaded+=config' > "$HOME/.p10k.zsh"
    for result in 1 0; do
        run zsh -fc '
            _df_shell=zsh _df_dir=$HOME _df_code_dir=$HOME _df_zsh=classic
            unset DOTFILES_ONCE
            loaded=""
            zmodload() { [[ $1 == zsh/mathfunc ]] && return "$result"; return 2; }
            result=$1
            . opt/dotfiles/prompt.sh
            if [[ $result == 1 ]]; then
                [[ $loaded == themeconfig ]]
            else
                [[ $loaded == cachethemeconfig ]]
            fi
        ' zsh "$result"
        [ "$status" -eq 0 ]
        grep -qx p10k "$HOME/zsh.prompt"
    done
}
@test "preferencias independientes de Bash y Zsh" {
    bash install.sh --apply
    bash -ic 'dotprompt arch --save'
    zsh -ic 'dotprompt classic --save'
    grep -qx arch "$HOME/.config/dotfiles/bash.prompt"
    grep -qx classic "$HOME/.config/dotfiles/zsh.prompt"
    bash -ic '[[ $PS1 == *"\\H"* ]]'
    zsh -ic '[[ $PS1 == *"%n"* ]]'
}
