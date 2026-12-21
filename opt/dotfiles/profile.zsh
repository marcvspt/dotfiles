# Variables
## Colores
### Globales
colors_init="\e["
txt_regul="${colors_init}0"
txt_bold="${colors_init}1"
color_red=";31m"
color_green=";32m"
color_yellow=";33m"
colors_end="${txt_regul}m"
col_txt_bld_red="${txt_regul}${color_red}"
col_txt_bld_grn="${txt_bold}${color_green}"
col_txt_bld_ylw="${txt_bold}${color_yellow}"

# Configuraciones
## Change cursor shape for different vi modes.
function zle-keymap-select() {
	if [[ $KEYMAP == vicmd ]] || [[ $1 = 'block' ]]; then
		echo -ne '\e[1 q'
	elif [[ $KEYMAP == main ]] || [[ $KEYMAP == viins ]] || [[ $KEYMAP = '' ]] || [[ $1 = 'beam' ]]; then
		echo -ne '\e[5 q'
	fi
}
zle -N zle-keymap-select

## Start with beam shape cursor on zsh startup and after every command.
function zle-line-init() {
	zle-keymap-select 'beam'
}

## for setting history length see HISTSIZE and HISTFILESIZE
HISTFILE=~/.zsh_history
HISTSIZE=1000
SAVEHIST=2000

## Resolve burpsuite problems
export _JAVA_AWT_WM_NONREPARENTING=1

# Bindkeys for some shortcuts
bindkey "^[[H" beginning-of-line	# inicio
bindkey "^[[F" end-of-line			# fin
bindkey "^[[3~" delete-char			# delete
bindkey "^[[1;3C" forward-word		# alt + ->
bindkey "^[[1;3D" backward-word		# alt + <-
bindkey '^[[1;5C' forward-word		# ctrl + ->
bindkey '^[[1;5D' backward-word		# ctrl + <-
bindkey '^[[3;5~' kill-word			# ctrl + Supr
bindkey '^U' backward-kill-line		# ctrl + U

WORDCHARS=${WORDCHARS//\/}
_df_shell=zsh
if [ -r "$_df_code_dir/init.sh" ]; then
    . "$_df_code_dir/init.sh"
fi

## Colores del zsh
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)
ZSH_HIGHLIGHT_STYLES[default]='none'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,underline'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=green,underline'
ZSH_HIGHLIGHT_STYLES[path]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[path_pathseparator]=
ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]=
ZSH_HIGHLIGHT_STYLES[globbing]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[command-substitution]='none'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[process-substitution]='none'
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='none'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]='fg=yellow,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[rc-quote]='fg=magenta'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[assign]='fg=yellow,bold'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[comment]='fg=black,bold'
ZSH_HIGHLIGHT_STYLES[named-fd]='none'
ZSH_HIGHLIGHT_STYLES[numeric-fd]='none'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=red,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-4]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-5]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]='standout'

## Funciones avanzadas de zsh
autoload -Uz compinit
mkdir -p ~/.cache && compinit -d ~/.cache/zcompdump
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' rehash true
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'

## Plugins
path_plugins=/usr/share
for plugin_root in /usr/share/zsh/plugins /usr/local/share /opt/homebrew/share; do
    [[ ! -d $plugin_root/zsh-autosuggestions ]] || path_plugins=$plugin_root
done

### Sugerencias de comandos
auto_sugg="$path_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
if [[ -f $auto_sugg ]]; then
	source $auto_sugg
fi

### Activar sugerencias de instalacion de comandos 'command-not-found'
if [ -f /etc/zsh_command_not_found ]; then
    . /etc/zsh_command_not_found
fi

### Activar Syntax highlight para comandos
syntax_high="$path_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
if [[ -f $syntax_high ]]; then
	ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=gray'
	source $syntax_high
fi

### Agregar 'sudo' al principio con presionar dos veces 'Esc'
sudo_plug="$_df_code_dir/current/plugins/sudo.plugin.zsh"
[[ -r $sudo_plug ]] || sudo_plug=/opt/zsh-sudo/sudo.plugin.zsh
if [[ -f $sudo_plug ]]; then
	source $sudo_plug
fi

### Alias de git predefinidos
git_plug="$_df_code_dir/current/plugins/git.plugin.zsh"
[[ -r $git_plug ]] || git_plug=/opt/zsh-git/git.plugin.zsh
if [[ ${_df_git:-true} == true && -f $git_plug ]]; then
    if [[ -r $_df_code_dir/current/plugins/git.zsh ]]; then
        source "$_df_code_dir/current/plugins/git.zsh"
    fi
	source $git_plug
fi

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

## Colores de advertencias y errores para comando 'gcc'
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# Funciones custom
## Crear directorios para pentest/CTFs
function mkt() {
	/usr/bin/mkdir {scans,content,exploits}
}

## Extaer puertos abiertos de archivo generado con 'nmap -oG'
function extract_ports() {
	local file_name=$1
	local ports="$(/usr/bin/cat $file_name | /usr/bin/grep -oP '\d{1,5}/open/[t,c,p,u,d]' | /usr/bin/awk '{print $1}' FS='/' | /usr/bin/xargs | /usr/bin/tr ' ' ',')"
	local ip_address="$(/usr/bin/cat $file_name | /usr/bin/grep -oP '^Host: .* \(\)' | /usr/bin/head -n 1 | /usr/bin/sort -u | /usr/bin/awk '{print $2}')"
	echo -e "\n[*] Extracting information...\n" > extractPorts.tmp
	echo -e "\t[*] IP Address: $ip_address"  >> extractPorts.tmp
	echo -e "\t[*] Open ports: $ports\n"  >> extractPorts.tmp
	echo $ports | /usr/bin/tr -d '\n' | /usr/bin/xclip -sel clip
	echo -e "[*] Ports copied to clipboard\n"  >> extractPorts.tmp

	if command -v bat >/dev/null 2>&1; then
		/usr/bin/bat -l c --paging=never extractPorts.tmp
	elif command -v batcat >/dev/null 2>&1; then
		/usr/bin/batcat -l c --paging=never extractPorts.tmp
	else
		/usr/bin/cat extractPorts.tmp
	fi

	/usr/bin/rm extractPorts.tmp
}

## Eliminar archivos con técnicas anti recuperación
function rmk() {
	/usr/bin/scrub -p dod $1
	/usr/bin/shred -zun 10 -v $1
}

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
