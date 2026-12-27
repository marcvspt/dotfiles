# Visual Studio Code en Linux y Windows con WSL

**Para ver dos archivos lado a lado**, abre el primero con `Ctrl+P`, pulsa `Ctrl+\` para dividir el editor y usa `Ctrl+P` otra vez para abrir el segundo archivo en el nuevo grupo. Cambia de lado con `Ctrl+1` y `Ctrl+2`.

## Atajos de teclado

Estos son los [atajos predeterminados de VS Code](https://code.visualstudio.com/docs/reference/default-keybindings) con el foco en el editor. En una ventana de Windows conectada a WSL usa los atajos de Windows.

| Acción | Atajo | Detalle |
| --- | --- | --- |
| Abrir la paleta de comandos | `Ctrl+Shift+P` | Busca una acción por nombre. |
| Buscar un archivo | `Ctrl+P` | Escribe parte del nombre o de la ruta. |
| Ir a una línea | `Ctrl+G` | Escribe el número y pulsa `Enter`. |
| Buscar o reemplazar | `Ctrl+F` / `Ctrl+H` | Trabaja en el archivo activo. |
| Buscar en el proyecto | `Ctrl+Shift+F` | Abre una coincidencia para ver su contexto. |
| Añadir la siguiente coincidencia | `Ctrl+D` | Selecciona primero el texto que quieras repetir. |
| Mover líneas | `Alt+↑` / `Alt+↓` | Mueve la línea actual o el bloque seleccionado. |
| Comentar o descomentar | `Ctrl+/` | Usa la sintaxis del lenguaje activo. |
| Dar formato al documento | Linux `Ctrl+Shift+I` · Windows `Shift+Alt+F` | Requiere un formateador para ese lenguaje. |
| Ajustar líneas largas a la vista | `Alt+Z` | Conserva los saltos de línea del archivo. |
| Guardar | `Ctrl+S` | En un archivo nuevo pide la ubicación. |
| Consultar atajos | `Ctrl+K`, luego `Ctrl+S` | Suelta la primera combinación antes de pulsar la segunda. |

Si te cuesta escribir la barra invertida de `Ctrl+\`, busca «Dividir editor» en la paleta de comandos.

## Práctica con dos archivos y la terminal

1. Desde la raíz de este repositorio, ejecuta `code .` o usa **Archivo → Abrir carpeta**. Empieza con un solo grupo de editores.
2. Abre `home/bashrc` con `Ctrl+P`. Pulsa `Ctrl+\` y abre `home/zshrc` en el segundo grupo.
3. Pulsa `Ctrl+1` y busca `profile.bash` con `Ctrl+F`. Cierra la búsqueda con `Esc`. Pulsa `Ctrl+2` y busca `profile.zsh`. Verás qué módulo carga cada shell.
4. Abre **Terminal → Nueva terminal**. En Bash o Zsh ejecuta `pwd` y comprueba que estás en el directorio del proyecto. Pulsa `Ctrl+1` para volver al primer editor.

## Dotfiles y WSL

En Linux, consulta la [instalación manual por distribución](README.md#aplicaciones-de-instalación-manual). El instalador de dotfiles deja las preferencias y extensiones de VS Code a tu cargo.

Para [trabajar con WSL](https://code.visualstudio.com/docs/remote/wsl), instala VS Code en Windows con la opción de añadirlo al PATH y agrega la extensión **WSL** de Microsoft. Abre una sesión nueva de tu distribución en [Windows Terminal](windows-terminal.md), entra en el proyecto y ejecuta `code .`. La primera conexión puede descargar componentes dentro de Linux.

Comprueba que el indicador remoto de la esquina inferior izquierda muestre WSL y tu distribución. Abre una terminal integrada nueva y ejecuta `uname -s`. Debe aparecer `Linux`. Para ver los iconos del prompt, instala la [fuente en Windows](windows-terminal.md#dotfiles-y-tipografía) y elige `FiraCode Nerd Font Mono` en el ajuste `terminal.integrated.fontFamily` de VS Code.
