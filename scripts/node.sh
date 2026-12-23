# La instalación de Node queda en la cuenta del usuario, fuera del gestor del sistema.
install_node_tools() (
    set -euo pipefail
    local fnm_bin=$1 init bin prefix version
    [[ -x $fnm_bin ]] || die "Falta fnm en $fnm_bin"
    # Un proyecto local puede fijar otra versión de Node o de pnpm.
    cd "$HOME"
    export PATH="${fnm_bin%/*}:$PATH"
    unset FNM_MULTISHELL_PATH
    init=$("$fnm_bin" env --shell bash) || return 1
    eval "$init"
    "$fnm_bin" install --lts --use || return 1

    # Nunca recurrir accidentalmente a un npm del sistema ni a un prefix de .npmrc.
    bin="${FNM_MULTISHELL_PATH:?fnm no activó una versión}/bin"
    [[ -x $bin/node && -x $bin/npm ]] || die 'La versión de Node de fnm no incluye npm'
    prefix=$(cd -P "$bin/.." && pwd -P)
    export PATH="$bin:$PATH"
    version=$("$bin/node" --version)
    message step "Node.js $version: instalar pnpm globalmente"
    "$bin/npm" install --global --prefix "$prefix" pnpm@latest || return 1
    [[ -x $bin/pnpm ]] || die "No se encontró pnpm en $bin"
    "$bin/pnpm" --version
    "$fnm_bin" default "$version"
    message ok "Node.js $version y pnpm disponibles con fnm"
)
