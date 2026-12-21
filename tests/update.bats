setup() {
    cd "$BATS_TEST_DIRNAME/.."
    source opt/bin/sys-update.sh
    apply=0
}
@test "los planes del actualizador son específicos de cada gestor" {
    for manager in apt apt-get dnf yum pacman brew; do
        run update_plan
        [ "$status" -eq 0 ]
        case $manager in
            apt) [[ $output == *'apt full-upgrade'* ]] ;;
            apt-get) [[ $output == *'apt-get dist-upgrade'* ]] ;;
            dnf) [[ $output == *'dnf upgrade --refresh'* ]] ;;
            yum) [[ $output == *'yum update'* ]] ;;
            pacman) [[ $output == *'pacman -Syu'* ]] ;;
            brew) [[ $output == *'brew upgrade'* && $output != *updatedb* ]] ;;
        esac
    done
}
@test "rechaza sistemas desconocidos y opciones incompatibles" {
    distro=unsupported
    choose_manager
    run update_plan
    [ "$status" -ne 0 ]
    run bash opt/bin/sys-update.sh --dry-run --apply
    [ "$status" -ne 0 ]
}
@test "una redirección conserva los símbolos sin escapes ANSI" {
    run message error prueba
    [ "$output" = '[x] prueba' ]
    export NO_COLOR=1
    run message ok listo
    [ "$output" = '[*] listo' ]
}
@test "el primer fallo detiene la actualización" {
    run bash -ec 'source opt/bin/sys-update.sh; manager=apt; apply=1; apt() { return 42; }; update_plan'
    [ "$status" -eq 42 ]
    [[ $output != *dpkg* ]]
}
