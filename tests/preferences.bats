setup() {
    cd "$BATS_TEST_DIRNAME/.."
    export DOTFILES_STAGE=$BATS_TEST_TMPDIR HOME=$BATS_TEST_TMPDIR/home
    mkdir -p "$HOME"
    source opt/bin/sys-update.sh
    source scripts/preferences.sh
    browser_choice=''
    vi_choice=''
    account_groups=''
    apply=1
    sudo() { echo "simulado: $*"; }
}

@test "el plan permite elegir alternativas y grupos sin modificar la cuenta" {
    run bash install.sh --dry-run --default-vi nvim --default-browser librewolf --groups wireshark --login-shell zsh
    [ "$status" -eq 0 ]
    [[ $output == *'/usr/bin/librewolf'*'/usr/bin/nvim'*wireshark*zsh* ]]
    [ ! -e "$HOME/.bashrc" ]
}

@test "rechaza grupos arbitrarios y protege el entorno de pruebas" {
    run bash install.sh --groups sudo --dry-run
    [ "$status" -ne 0 ]
    run bash install.sh --groups wireshark --apply
    [ "$status" -ne 0 ]
    [ ! -e "$HOME/.bashrc" ]
}

@test "solo añade grupos existentes que falten" {
    account_groups=www-data,wireshark,wireshark,tcpdump
    id() { if [[ $1 == -un ]]; then echo demo; else echo 'demo www-data'; fi; }
    getent() { [[ $2 != tcpdump ]]; }
    run apply_preferences
    [ "$status" -eq 0 ]
    [[ $output == *'simulado: usermod -aG wireshark demo'* ]]
}

@test "registra una alternativa solo si falta" {
    update-alternatives() { echo /usr/bin/other; }
    run choose_alternative vi /usr/bin/true
    [ "$status" -eq 0 ]
    [[ $output == *'simulado: update-alternatives --install'*'simulado: update-alternatives --set'* ]]
    update-alternatives() { echo /usr/bin/true; }
    run choose_alternative vi /usr/bin/true
    [[ $output != *'--install'* && $output == *'--set'* ]]
}

@test "el perfil de escritorio selecciona los tres archivos y WSL los omite" {
    source scripts/files.sh
    groups='desktop developer'
    for item in .Xdefaults .config/kitty/color.ini .config/kitty/kitty.conf; do selected "$item"; done
    groups=developer
    for item in .Xdefaults .config/kitty/color.ini .config/kitty/kitty.conf; do ! selected "$item"; done
}
