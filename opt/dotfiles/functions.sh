dotfiles() {
    local repo action
    IFS= read -r repo < "$HOME/.local/state/dotfiles/repository" || return 1
    case ${1:-help} in
        status|doctor|update|backup|restore|uninstall) action=--$1; shift ;;
        *) action=--help ;;
    esac
    command bash "$repo/install.sh" "$action" "$@"
}

wifi_scan() {
    command nmcli dev wifi list
}

wifi_connect() {
    [ "$#" -eq 1 ] || { printf '%s\n' 'Uso: wifi_connect "SSID" (nmcli pedirá la contraseña)' >&2; return 2; }
    command nmcli --ask dev wifi connect "$1"
}
