# Perfil independiente de root. No se cargan módulos ni paquetes de otra cuenta.
if [ "$EUID" = 0 ]; then
    export PATH=/usr/sbin:/usr/bin:/sbin:/bin
    . /opt/dotfiles/0/aliases.sh
    if [ -n "${ZSH_VERSION:-}" ]; then
        PS1='%F{red}%n@%m%f:%~%# '
    elif [ -n "${BASH_VERSION:-}" ]; then
        PS1='\[\033[1;31m\]\u@\h\[\033[0m\]:\w\$ '
    fi
fi
