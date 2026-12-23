# Windows Terminal con WSL

**Para abrir dos sesiones de Linux lado a lado**, elige tu distribución en el menú junto al botón `+` y pulsa `Alt+Shift+Plus`. Cambia de panel con `Alt+←` o `Alt+→`. Cada panel ejecuta una sesión independiente.

## Atajos de teclado

Estos son los [atajos predeterminados de Windows Terminal](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/actions). Comprueba tus asignaciones en **Configuración → Acciones** si usas otro mapa de teclado o has personalizado la aplicación.

| Acción | Atajo |
| --- | --- |
| Dividir en columnas, con el nuevo panel a la derecha | `Alt+Shift+Plus` |
| Dividir en filas, con el nuevo panel abajo | `Alt+Shift+Minus` |
| Duplicar el perfil activo con orientación automática | `Alt+Shift+D` |
| Cambiar el foco al panel vecino | `Alt+←/→/↑/↓` |
| Redimensionar el panel activo | `Alt+Shift+←/→/↑/↓` |
| Cerrar el panel activo o la pestaña si es el último | `Ctrl+Shift+W` |
| Abrir pestaña con el perfil predeterminado | `Ctrl+Shift+T` |
| Pestaña siguiente o anterior | `Ctrl+Tab` / `Ctrl+Shift+Tab` |
| Copiar selección o pegar | `Ctrl+Shift+C` / `Ctrl+Shift+V` |
| Buscar texto en la salida | `Ctrl+Shift+F` |
| Abrir la paleta de comandos | `Ctrl+Shift+P` |
| Abrir la configuración | `Ctrl+,` |

`Plus` y `Minus` representan las teclas de suma y resta del teclado principal. Si tu distribución de teclado dificulta usarlas, pulsa `Alt+Shift+D` o busca la acción de división en la paleta.

**Para ampliar un panel**, abre la paleta y busca «zoom» (`togglePaneZoom`). Ejecuta la acción otra vez para volver al mosaico. Puedes asignarle una combinación libre en **Configuración → Acciones**. Consulta la [guía de paneles de Microsoft](https://learn.microsoft.com/en-us/windows/terminal/panes).

## Práctica con Linux y PowerShell

1. En una pestaña de **PowerShell**, ejecuta `wsl.exe --list --verbose` para identificar las distribuciones instaladas. Si falta la tuya en el menú, puedes iniciarla con `wsl.exe -d Debian`, sustituyendo `Debian` por el nombre listado.
2. Abre el **perfil de tu distribución** desde el menú. Ejecuta `cd ~` y `pwd` para situarte en tu directorio personal de Linux.
3. Pulsa `Alt+Shift+D` para abrir otra sesión del perfil. Comprueba la ruta con `pwd`. Duplicar el perfil no copia los procesos de la primera shell y la ruta inicial puede variar.
4. Mantén pulsada `Alt` mientras eliges **PowerShell** en el menú de perfiles. Se abrirá en otro panel de la misma pestaña. Ejecuta `Get-Location` allí y usa `Alt+flecha` para regresar a Linux.
5. Ajusta el espacio con `Alt+Shift+flecha`. Cuando termines, escribe `exit` en las sesiones de prueba.

Si abriste Linux mediante `wsl.exe` desde PowerShell, el perfil de Windows Terminal sigue siendo PowerShell. Para que las pestañas nuevas abran Linux directamente, selecciona tu distribución en **Configuración → Inicio → Perfil predeterminado** y guarda. Puedes volver a elegir el perfil anterior en el mismo menú.

## Dotfiles y tipografía

Windows Terminal controla los paneles, las teclas y la fuente. Bash o Zsh dentro de WSL cargan los [dotfiles de Linux](README.md#archivos-y-preferencias). Los atajos de [Kitty](kitty.md) no se transfieren a Windows Terminal.

Ejecuta el [inicio rápido](README.md#inicio-rápido) dentro de la distribución Linux. El instalador [detecta WSL y WSLg](README.md#wsl-y-wslg) y omite el escritorio. Para desarrollo, `standard` y `server` solicitan los mismos paquetes en WSL. El perfil `cyber` añade las utilidades de seguridad de consola.

Si faltan iconos, instala [FiraCode Nerd Font Mono](https://www.nerdfonts.com/font-downloads) en Windows. En **Configuración → Perfiles → tu distribución → Apariencia**, selecciona esa fuente, guarda y abre una pestaña nueva. Para deshacerlo, vuelve a seleccionar la fuente anterior.

<a id="tmux"></a>

## Mantener sesiones con tmux

Para retomar procesos después de cerrar la terminal, inicia tmux **dentro de Linux**. Los tres perfiles incluyen tmux en la [base de consola](README.md#perfiles-comunes) al usar `--packages`. Comprueba su disponibilidad con `command -v tmux`. Si devuelve una ruta, crea una sesión desde Bash o Zsh.

```bash
tmux new -s trabajo
```

En cada fila, pulsa **Ctrl+B, suelta ambas teclas** y después pulsa la tecla indicada. Estas combinaciones controlan los paneles internos de tmux, tanto en Windows Terminal con WSL como en Kitty.

| Después de Ctrl+B | Acción |
| --- | --- |
| `%` | Dividir en dos columnas. |
| `"` | Dividir en dos filas. |
| Una flecha | Cambiar de panel. |
| `z` | Ampliar el panel activo o restaurar el mosaico. |
| `c` | Crear una ventana dentro de tmux. |
| `n` / `p` | Pasar a la ventana siguiente o anterior. |
| `d` | Desconectarte y dejar la sesión en ejecución. |
| `?` | Consultar los atajos. Pulsa `q` para salir de la ayuda. |

Para probarlo, ejecuta `top` dentro de tmux, pulsa `Ctrl+B` y luego `d`. En otra terminal de la misma distribución y con el mismo usuario, ejecuta lo siguiente.

```bash
tmux ls
tmux attach -t trabajo
```

Deberías volver a ver `top`. Pulsa `q` y escribe `exit` para cerrar la shell de prueba. Al cerrar la última shell de la sesión, esta termina. Si quieres volver después, usa `Ctrl+B` y luego `d`.

La sesión dura mientras siga funcionando el servidor tmux. Reiniciar el equipo, detener la distribución o ejecutar `wsl.exe --shutdown` termina sus procesos. Consulta la [guía de tmux](https://github.com/tmux/tmux/wiki/Getting-Started) y los [comandos de WSL](https://learn.microsoft.com/en-us/windows/wsl/basic-commands).
