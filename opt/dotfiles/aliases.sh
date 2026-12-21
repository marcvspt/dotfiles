if command -v nvim >/dev/null; then
    alias vi=nvim vim=nvim
    alias bashrconfig='nvim ~/.bashrc' zshconfig='nvim ~/.zshrc'
fi
for _df_cat in bat batcat; do
    if command -v "$_df_cat" >/dev/null; then
        alias cat="$_df_cat" catn="$_df_cat --style=plain"
        alias catp="$_df_cat --paging=never" catnp="$_df_cat --style=plain --paging=never"
        break
    fi
done
unset _df_cat
if command ls --color=auto -d . >/dev/null 2>&1; then
    alias ls='ls -CF --group-directories-first --color=auto'
    alias dir='dir --color=auto' vdir='vdir --color=auto'
    alias grep='grep --color=auto' fgrep='fgrep --color=auto' egrep='egrep --color=auto'
fi
if command -v lsd >/dev/null; then
    alias ls='lsd -F --group-directories-first --color=auto'
fi
alias ll='ls -l' la='ls -A' lla='ls -lA'
alias cp='cp -i' mv='mv -i' history='history 0'
if [ "$(uname -s)" = Linux ]; then
    alias rm='rm -I' diff='diff --color=auto' ip='ip --color=auto'
fi
