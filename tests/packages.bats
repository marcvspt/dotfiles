setup() {
    cd "$BATS_TEST_DIRNAME/.."
    source opt/bin/sys-update.sh
    source scripts/packages.sh
    repo=$PWD
    distro=debian
    wsl=0
    profile=full
    groups='desktop developer cybersecurity server'
    shells=both
}
@test "la base de cada familia incluye las dependencias de los alias y el prompt" {
    groups=minimal
    for distro in debian kali arch fedora darwin; do
        select_packages
        for pkg in bat lsd fzf neovim starship zsh zsh-autosuggestions zsh-syntax-highlighting; do
            [[ " ${packages[*]} " == *" $pkg "* ]]
        done
        [ "$(printf '%s\n' "${packages[@]}" | sort -u | wc -l)" -eq "${#packages[@]}" ]
    done
}
@test "Debian completo conserva los paquetes manuales originales" {
    select_packages
    [[ " ${packages[*]} " == *' ncat '* ]]
    for pkg in alsa-utils bat cmake command-not-found curl dnsutils docker-compose docker.io flameshot fzf gcc gettext gettext-base gettext-doc gettext-el git gzip html2text htop httpie imagemagick iptables jq kitty lsd make moreutils nano neovim netmask net-tools openssl openvpn p7zip p7zip-full plocate python3 python3-pip python-is-python3 ranger starship suckless-tools tree ufw unzip vim wget xclip xterm zip zsh zsh-autosuggestions zsh-syntax-highlighting libreoffice libreoffice-l10n-es libreoffice-help-es; do
        [[ " ${packages[*]} " == *" $pkg "* ]]
    done
}
@test "Kali y WSL distinguen paquetes gráficos, contenedores y utilidades X11" {
    distro=kali
    select_packages
    [[ " ${packages[*]} " == *' wireshark '* ]]
    wsl=1
    groups='developer cybersecurity server'
    shells=bash
    select_packages
    for pkg in tcpdump xclip xterm suckless-tools; do
        [[ " ${packages[*]} " == *" $pkg "* ]]
    done
    for pkg in zsh zsh-autosuggestions zsh-syntax-highlighting chromium wireshark kitty docker.io libreoffice; do
        [[ " ${packages[*]} " != *" $pkg "* ]]
    done
}
@test "APT omite paquetes sin candidato y conserva los disponibles" {
    apt-cache() {
        case $2 in
            bat|lsd) echo '  Candidate: 1.0' ;;
            absent) echo '  Candidate: (none)' ;;
            unknown) return 0 ;;
        esac
    }
    packages=(bat absent unknown lsd)
    available_apt_packages
    [ "${packages[*]}" = 'bat lsd' ]
}
