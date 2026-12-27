setup() {
    cd "$BATS_TEST_DIRNAME/.."
    source opt/bin/sys-update.sh
    apply=0
    wsl=0
    system_updated=0
    unset DOTFILES_STAGE
}
@test "Kali y Debian priorizan la actualización completa antes del instalador" {
    for distro in kali debian; do
        choose_manager
        run before_install
        [ "$status" -eq 0 ]
        [[ $output == *"sudo apt update"*"DEBIAN_FRONTEND=noninteractive"*"apt full-upgrade -y"*"reiniciar"* ]]
    done
}
@test "el plan no duplica la actualización de índices" {
    export DOTFILES_STAGE=$BATS_TEST_TMPDIR
    export HOME=$DOTFILES_STAGE/home
    mkdir -p "$HOME"
    run bash install.sh --profile cyber --packages --dry-run
    [ "$status" -eq 0 ]
    [[ $output == *"full-upgrade"*".bashrc"*"Paquetes"* ]]
    [ "$(grep -c 'sudo apt update' <<< "$output")" -eq 1 ]
    [ ! -e "$DOTFILES_STAGE/opt" ]
}
@test "una actualización fallida detiene el proceso antes de escribir" {
    run bash -ec 'source opt/bin/sys-update.sh; manager=apt; wsl=0; apply=1; sudo() { echo "$*"; return 41; }; before_install; echo instalando'
    [ "$status" -eq 41 ]
    [[ $output != *instalando* && $output != *full-upgrade* ]]
}
@test "alternativas apt-get, Fedora y Arch" {
    for manager in apt-get dnf yum pacman; do
        run before_install
        [ "$status" -eq 0 ]
        case $manager in
            apt-get) [[ $output == *'apt-get dist-upgrade -y'* ]] ;;
            dnf) [[ $output == *'dnf upgrade --refresh -y'* ]] ;;
            yum) [[ $output == *'yum update -y'* ]] ;;
            pacman) [[ $output == *'pacman -Syu --noconfirm'* ]] ;;
        esac
    done
}
@test "ID_LIKE resuelve distribuciones derivadas" {
    distro=derivada
    distro_like='ubuntu debian'
    choose_manager
    [ "$family" = apt ]
    distro_like='rhel fedora'
    choose_manager
    [ "$family" = fedora ]
    distro_like=arch
    choose_manager
    [ "$family" = arch ]
}
@test "los scripts de usuario se recuperan sin tocar los de otras cuentas" {
    export DOTFILES_STAGE=$BATS_TEST_TMPDIR
    export HOME=$DOTFILES_STAGE/home
    mine=$DOTFILES_STAGE/opt/dotfiles/$UID
    other=$DOTFILES_STAGE/opt/dotfiles/other
    mkdir -p "$HOME" "$mine" "$other"
    echo original > "$mine/init.sh"
    echo personal > "$other/init.sh"
    bash install.sh --apply
    bash install.sh --uninstall --apply
    grep -qx original "$mine/init.sh"
    grep -qx personal "$other/init.sh"
}
@test "la simulación aislada nunca ejecuta sudo ni descarga extras" {
    export DOTFILES_STAGE=$BATS_TEST_TMPDIR
    export HOME=$DOTFILES_STAGE/home
    mkdir -p "$HOME"
    run bash install.sh --profile cyber --packages --apply
    [ "$status" -ne 0 ]
    [ ! -e "$HOME/.bashrc" ]
}
