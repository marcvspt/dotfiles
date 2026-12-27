setup() {
    cd "$BATS_TEST_DIRNAME/.."
    source opt/bin/sys-update.sh
    source scripts/packages.sh
    repo=$PWD
    distro=debian
    wsl=0
    profile=cyber
    shells=both
}
@test "la base de cada familia incluye las dependencias de los alias y el prompt" {
    for distro in debian kali arch fedora darwin; do
        profile=server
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
@test "cyber WSL conserva las utilidades de consola de Kali y Docker" {
    distro=kali
    select_packages
    [[ " ${packages[*]} " == *' wireshark '* ]]
    wsl=1
    groups=''
    shells=bash
    select_packages
    for pkg in tcpdump docker.io docker-compose shellcheck; do
        [[ " ${packages[*]} " == *" $pkg "* ]]
    done
    for pkg in zsh zsh-autosuggestions zsh-syntax-highlighting chromium wireshark kitty xclip xterm suckless-tools libreoffice; do
        [[ " ${packages[*]} " != *" $pkg "* ]]
    done
}
@test "standard sin interfaz equivale a server y cyber solo añade sus propias herramientas" {
    for distro in debian kali; do
        profile=server
        wsl=0
        select_packages
        base="${packages[*]}"
        [[ $base == *docker.io* && $base == *build-essential* && $base != *kitty* && $base != *shellcheck* ]]
        profile=standard
        select_packages
        [[ " ${packages[*]} " == *' kitty '* && " ${packages[*]} " == *' xclip '* ]]
        wsl=1
        select_packages
        [ "${packages[*]}" = "$base" ]
        [[ " $groups " != *' desktop '* ]]
        profile=cyber
        select_packages
        [[ " ${packages[*]} " == *' shellcheck '* && " ${packages[*]} " != *' chromium '* ]]
    done
}
@test "Debian y Kali comparten cyber y reservan Node para fnm" {
    for distro in debian kali; do
        for profile in standard server cyber; do
            for wsl in 0 1; do
                select_packages
                list=" ${packages[*]} "
                [[ $list != *' nodejs '* && $list != *' npm '* ]]
                if [[ $profile == cyber ]]; then
                    [[ $list == *' rlwrap '* && $list == *' tcpdump '* ]]
                fi
                for pkg in chromium torbrowser-launcher wireshark; do
                    if [[ $profile == cyber && $wsl == 0 ]]; then
                        [[ $list == *" $pkg "* ]]
                    else
                        [[ $list != *" $pkg "* ]]
                    fi
                done
            done
        done
    done
}
@test "Arch y Fedora conservan la consola sin escritorio y delegan Node en fnm" {
    for distro in arch fedora; do
        profile=server
        wsl=0
        select_packages
        base="${packages[*]}"
        [[ $base == *docker-compose* && $base == *alsa-utils* && $base != *kitty* ]]
        profile=standard
        wsl=1
        select_packages
        [ "${packages[*]}" = "$base" ]
        profile=cyber
        select_packages
        [[ " ${packages[*]} " == *' openvpn '* && " ${packages[*]} " != *wireshark* ]]
        wsl=0
        select_packages
        [[ " ${packages[*]} " == *' kitty '* && " ${packages[*]} " == *wireshark* ]]
        [[ " ${packages[*]} " != *' nodejs '* && " ${packages[*]} " != *' npm '* ]]
    done
}
@test "Homebrew separa las aplicaciones de las fórmulas y server omite los casks" {
    distro=darwin
    brew() { echo "$*"; }
    apply=1
    select_packages
    run install_packages
    [ "$status" -eq 0 ]
    [[ $output == *'install --formula bash '* ]]
    [[ $output == *'install --cask kitty libreoffice tor-browser wireshark-app'* ]]
    [[ " ${formulae[*]} " != *' node '* && " ${formulae[*]} " != *' kitty '* ]]
    profile=server
    select_packages
    run install_packages
    [ "$status" -eq 0 ]
    [[ $output != *--cask* && $output == *imagemagick* ]]
}
@test "Fedora omite paquetes ausentes con dnf y yum" {
    sudo() { printf '%s\n' 'bash.x86_64 5 @system' 'ImageMagick.aarch64 7 updates' 'bash.x86_64 5 fedora'; }
    for manager in dnf yum; do
        packages=(bash absent ImageMagick)
        available_rpm_packages
        [ "${packages[*]}" = 'bash ImageMagick' ]
    done
}
@test "el instalador acepta las confirmaciones sin perder el filtro de servidor" {
    apply=1
    profile=server
    packages=(bat lsd)
    apt() { return 99; }
    apt-get() { return 99; }
    dnf() { return 99; }
    yum() { return 99; }
    pacman() { return 99; }
    sudo() { echo "simulado $*"; }
    available_apt_packages() { :; }
    available_rpm_packages() { :; }
    for manager in apt apt-get dnf yum pacman; do
        case $manager in
            apt|apt-get) family=apt ;;
            dnf|yum) family=fedora ;;
            pacman) family=arch ;;
        esac
        run install_packages
        [ "$status" -eq 0 ]
        case $family in
            apt) [[ $output == *'simulado env DEBIAN_FRONTEND=noninteractive'*"$manager install -y"*'--force-confold --no-install-recommends bat lsd'* ]] ;;
            fedora) [[ $output == *"simulado $manager install -y bat lsd"* ]] ;;
            arch) [[ $output == *'simulado pacman -S --needed --noconfirm bat lsd'* ]] ;;
        esac
    done
}
@test "APT omite paquetes sin candidato y conserva los disponibles" {
    apt-cache() {
        case $2 in
            bat|lsd|bind9-dnsutils) echo '  Candidate: 1.0' ;;
            absent|dnsutils) echo '  Candidate: (none)' ;;
            unknown) return 0 ;;
        esac
    }
    packages=(bat absent unknown lsd dnsutils)
    available_apt_packages
    [ "${packages[*]}" = 'bat lsd bind9-dnsutils' ]
}
