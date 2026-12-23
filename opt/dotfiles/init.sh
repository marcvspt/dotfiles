# Compartido por Bash y Zsh. Las preferencias son datos, nunca código.
_df_dir=$HOME/.config/dotfiles
_df_aliases=true
_df_fzf=true
_df_fnm=true
_df_git=true
_df_bash=starship
_df_zsh=p10k
if [ -r "$_df_dir/settings.conf" ]; then
    while IFS='=' read -r key value || [ -n "$key" ]; do
        case $key in
            ENABLE_ALIASES) _df_aliases=$value ;;
            ENABLE_FZF) _df_fzf=$value ;;
            ENABLE_FNM) _df_fnm=$value ;;
            ENABLE_GIT_PLUGIN) _df_git=$value ;;
            BASH_PROMPT) _df_bash=$value ;;
            ZSH_PROMPT) _df_zsh=$value ;;
            EDITOR) command -v "$value" >/dev/null && export EDITOR="$value" ;;
            TERMINAL) export TERMINAL="$value" ;;
            THEME) export DOTFILES_THEME="$value" ;;
        esac
    done < "$_df_dir/settings.conf"
    unset key value
fi

_df_first() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in
        *":$1:"*) ;;
        *) export PATH="$1${PATH:+:$PATH}" ;;
    esac
}
_df_path() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in
        *":$1:"*) ;;
        *) export PATH="${PATH:+$PATH:}$1" ;;
    esac
}
for _df_item in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin /snap/bin /opt/bin /usr/games /usr/local/games /usr/share/games /usr/sandbox "$HOME/.local/bin"; do
    _df_path "$_df_item"
done
unset _df_item
if [ "$_df_fzf" = true ]; then _df_first "$HOME/.fzf/bin"; fi
if [ "$_df_fnm" = true ]; then _df_first "$HOME/.local/share/fnm"; fi
_df_first "$_df_code_dir/bin"
_df_first "$_df_code_dir/tools/bin"
_df_first "$_df_code_dir/current/bin"
if [ "$_df_fnm" = true ]; then
    if command -v fnm >/dev/null && _df_code=$(fnm env --shell "$_df_shell"); then
        eval "$_df_code"
    fi
fi
if [ "$_df_fzf" = true ]; then
    if [ -x "$_df_code_dir/current/bin/fzf" ] && _df_code=$("$_df_code_dir/current/bin/fzf" "--$_df_shell"); then
        eval "$_df_code"
    elif [ -r "$HOME/.fzf.$_df_shell" ]; then
        . "$HOME/.fzf.$_df_shell"
    elif command -v fzf >/dev/null && _df_code=$(fzf "--$_df_shell" </dev/null 2>/dev/null); then
        eval "$_df_code"
    fi
fi
unset _df_code
if command -v dircolors >/dev/null; then
    if [ -r "$HOME/.dircolors" ]; then
        eval "$(dircolors -b "$HOME/.dircolors")"
    else
        eval "$(dircolors -b)"
    fi
fi
if [ "$_df_aliases" = true ]; then
    . "$_df_code_dir/aliases.sh"
fi
. "$_df_code_dir/functions.sh"
. "$_df_code_dir/prompt.sh"
