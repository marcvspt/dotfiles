setup() {
    export HOME="$BATS_TEST_TMPDIR/home con espacios"
    source "$BATS_TEST_DIRNAME/../scripts/node.sh"
    mkdir -p "$HOME/lts/bin"
    ln -s lts "$HOME/runtime"
    cat > "$HOME/fnm" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$HOME/log"
if [[ $1 == env ]]; then echo 'export FNM_MULTISHELL_PATH="$HOME/runtime"'; fi
EOF
    cat > "$HOME/lts/bin/node" <<'EOF'
#!/usr/bin/env bash
echo v24.0.0
EOF
    cat > "$HOME/lts/bin/npm" <<'EOF'
#!/usr/bin/env bash
[[ $# == 5 && $4 == "$HOME/lts" ]] || exit 2
echo "$*" >> "$HOME/log"
cp "$HOME/lts/bin/node" "$HOME/lts/bin/pnpm"
EOF
    chmod +x "$HOME/fnm" "$HOME/lts/bin/"*
}
message() { :; }
die() { echo "$*" >&2; exit 1; }

@test "pnpm global usa el prefijo real de la LTS que activa fnm" {
    run install_node_tools "$HOME/fnm"
    [ "$status" -eq 0 ]
    grep -Fxq 'install --lts --use' "$HOME/log"
    grep -Fxq "install --global --prefix $HOME/lts pnpm@latest" "$HOME/log"
    grep -Fxq 'default v24.0.0' "$HOME/log"
}

@test "si falta npm en fnm se detiene antes de cambiar la versión predeterminada" {
    mv "$HOME/lts/bin/npm" "$HOME/npm"
    run install_node_tools "$HOME/fnm"
    [ "$status" -ne 0 ]
    [[ $output == *'no incluye npm'* ]]
    ! grep -Eq 'global|default' "$HOME/log"
}
