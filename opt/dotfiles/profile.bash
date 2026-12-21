# Colors
colors_init="\e[" # Initialization

## Options
txt_regul="${colors_init}0"
txt_bold="${colors_init}1"

## Base colors
color_red=";31m"
color_green=";32m"
color_yellow=";33m"
color_blue=";34m"
color_purple=";35m"
color_white=";37m"

colors_end="${txt_regul}m" # RESET-END COLORS

## Bold text colors
col_txt_bld_red="${txt_bold}${color_red}"
col_txt_bld_grn="${txt_bold}${color_green}"
col_txt_bld_ylw="${txt_bold}${color_yellow}"
col_txt_bld_blu="${txt_bold}${color_blue}"
col_txt_bld_pur="${txt_bold}${color_purple}"
col_txt_bld_wht="${txt_bold}${color_white}"

# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
	*i*)
		;;
	*)
		return
		;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTFILE=~/.bash_history
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/usr/bin/sh lesspipe)"


# Configuración de prompt
# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
	debian_chroot=$(/usr/bin/cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
	xterm-color|*-256color)
		color_prompt=yes
		;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
	if [ -x /usr/bin/tput ] && /usr/bin/tput setaf 1 >&/dev/null; then
		# We have color support; assume it's compliant with Ecma-48
		# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
		# a case would tend to support setf rather than setaf.)
		color_prompt=yes
	else
		color_prompt=
	fi
fi

## Prompt para debian, ubuntu, etc.
if [ "$color_prompt" = yes ]; then
	PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
	PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
	xterm*|rxvt*)
		PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
		;;
	*)
		;;
esac

## Colores de advertencias y errores para comando 'gcc'
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

## Colores para comando 'man'
function man() {
	/usr/bin/env \
	LESS_TERMCAP_mb=$(echo -e "${col_txt_bld_red}") \
	LESS_TERMCAP_md=$(echo -e "${col_txt_bld_red}") \
	LESS_TERMCAP_me=$(echo -e "${colors_end}") \
	LESS_TERMCAP_se=$(echo -e "${colors_end}") \
	LESS_TERMCAP_so=$(echo -e "${col_txt_bld_ylw}") \
	LESS_TERMCAP_ue=$(echo -e "${colors_end}") \
	LESS_TERMCAP_us=$(echo -e "${col_txt_bld_grn}") \
	man "$@"
}

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
	. ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		. /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		. /etc/bash_completion
	fi
fi

_df_shell=bash
if [ -r "$_df_code_dir/init.sh" ]; then
    . "$_df_code_dir/init.sh"
fi

# Funciones cutom
## Formato de 'PS Credential' de Windows
function ps_credential() {
	if command -v bat >/dev/null 2>&1; then
		/usr/bin/bat -l powershell --paging=never /opt/help/pscredential
	elif command -v batcat >/dev/null 2>&1; then
		/usr/bin/batcat -l powershell --paging=never /opt/help/pscredential
	else
		/usr/bin/cat /opt/help/pscredential
	fi
}

## Comandos para persistencia en Windows
function persistence() {
	if command -v bat >/dev/null 2>&1; then
		/usr/bin/bat -l cmd --paging=never /opt/help/persistence
	elif command -v batcat >/dev/null 2>&1; then
		/usr/bin/batcat -l cmd --paging=never /opt/help/persistence
	else
		/usr/bin/cat /opt/help/persistence
	fi
}

## Comandos para crear certificados digitales
function create_cert() {
	if command -v bat >/dev/null 2>&1; then
		/usr/bin/bat -l bash --paging=never /opt/help/createcert
	elif command -v batcat >/dev/null 2>&1; then
		/usr/bin/batcat -l bash --paging=never /opt/help/createcert
	else
		/usr/bin/cat /opt/help/createcert
	fi
}
