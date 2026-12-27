# Una shell hija aísla los hooks del tema y conserva la sesión original.
dotprompt() {
    local choice=${1:-} tmp
    case "$_df_shell:$choice" in
        bash:classic|bash:arch|bash:generic|zsh:classic|*:starship|zsh:p10k) ;;
        *) printf '%s\n' 'Bash: classic, arch, generic, starship. Zsh: classic, p10k, starship. Opción: --save' >&2; return 2 ;;
    esac
    if [ "$choice" = starship ] && ! command -v starship >/dev/null; then
        printf '%s\n' 'Falta Starship' >&2
        return 1
    fi
    if [ "$choice" = p10k ] && [ ! -r "$_df_theme" ]; then
        printf '%s\n' 'Falta Powerlevel10k' >&2
        return 1
    fi
    case "${2:-}" in
        --save)
            tmp=$(mktemp "$_df_dir/.prompt.XXXXXX") || return 1
            printf '%s\n' "$choice" > "$tmp" && command mv -f "$tmp" "$_df_dir/$_df_shell.prompt"
            ;;
        '') DOTFILES_ONCE="$choice" command "$_df_shell" -i ;;
        *) return 2 ;;
    esac
}

_df_theme=$_df_code_dir/current/powerlevel10k/powerlevel10k.zsh-theme
[ -r "$_df_theme" ] || _df_theme=$HOME/powerlevel10k/powerlevel10k.zsh-theme
_df_choice=$_df_bash
if [ "$_df_shell" = zsh ]; then
    _df_choice=$_df_zsh
    PS1='%n@%m:%~%# '
fi
if [ -r "$_df_dir/$_df_shell.prompt" ]; then
    IFS= read -r _df_choice < "$_df_dir/$_df_shell.prompt"
fi
_df_choice=${DOTFILES_ONCE:-$_df_choice}
unset DOTFILES_ONCE
case "$_df_shell:$_df_choice" in
    bash:arch)
        PS1='\[\033[1;34m\][\[\033[1;37m\]\u@\H \[\033[1;35m\]\w\[\033[1;34m\]] '
        if [ "$EUID" -eq 0 ]; then PS1+='\[\033[1;31m\]# '
        else PS1+='\[\033[1;32m\]\$ '; fi
        PS1+='\[\033[0m\]' ;;
    bash:generic)
        if [ "$EUID" -eq 0 ]; then PS1='\[\033[1;31m\]'
        else PS1='\[\033[1;33m\]'; fi
        PS1+='\u@\h:\[\033[1;34m\]\w\[\033[1;37m\]\$ \[\033[0m\]' ;;
    zsh:p10k)
        if [ -r "$_df_theme" ] && ! zmodload zsh/mathfunc 2>/dev/null; then
            printf '%s\n' 'Dotfiles: no se pudo cargar zsh/mathfunc. Se usará el prompt clásico en esta sesión.' >&2
        elif [ -r "$_df_theme" ]; then
            if [ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh" ]; then
                . "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${USER}.zsh"
            fi
            . "$_df_theme"
            if [ -r "$HOME/.p10k.zsh" ]; then . "$HOME/.p10k.zsh"; fi
        fi ;;
    *:starship)
        if command -v starship >/dev/null && _df_init=$(starship init "$_df_shell"); then
            eval "$_df_init"
        fi
        unset _df_init ;;
esac
