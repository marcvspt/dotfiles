# Kitty en Kali y Debian

**Para trabajar en dos paneles**, pulsa `Ctrl+Shift+Enter`, cambia de panel con `Ctrl+←` o `Ctrl+→` y usa `Ctrl+Shift+Z` dos veces para ampliar el panel activo y volver al mosaico.

Kitty llama *window* a cada panel dentro de una pestaña. Cada panel tiene su propia shell. Una pestaña agrupa paneles y una ventana del escritorio puede contener varias pestañas.

## Atajos de teclado

Los atajos marcados como **locales** vienen de [kitty.conf](config/kitty/kitty.conf). El resto son [atajos predeterminados de Kitty](https://sw.kovidgoyal.net/kitty/overview/). Las teclas unidas con `+` se pulsan juntas.

| Acción | Atajo | Detalle |
| --- | --- | --- |
| Abrir panel | `Ctrl+Shift+Enter` | Local. Conserva el directorio activo. |
| Ir al panel vecino | `Ctrl+←/→/↑/↓` | Local. Usa una sola flecha. |
| Ampliar o restaurar panel | `Ctrl+Shift+Z` | Local. Alterna entre la vista apilada y la distribución anterior. |
| Cambiar tamaños | `Ctrl+Shift+R` | Sigue las instrucciones en pantalla. |
| Cambiar distribución | `Ctrl+Shift+L` | Recorre los diseños disponibles en la pestaña. |
| Cerrar panel | `Ctrl+Shift+W` | Al cerrar el último también se cierra la pestaña. |
| Abrir pestaña | `Ctrl+Shift+T` | Local. Conserva el directorio activo. |
| Pestaña anterior o siguiente | `Ctrl+Shift+←` / `Ctrl+Shift+→` | Añade Shift para cambiar de pestaña en vez de panel. |
| Cerrar pestaña | `Ctrl+Shift+Q` | Afecta a todos sus paneles. Guarda el trabajo primero. |
| Abrir otra ventana del escritorio | `Ctrl+Shift+N` | Abre una ventana independiente. |
| Copiar selección o pegar | `Ctrl+Shift+C` / `Ctrl+Shift+V` | Usa el portapapeles del sistema. |
| Guardar selección o pegar en el primer búfer | `F1` / `F2` | Local. Búfer interno A. |
| Guardar selección o pegar en el segundo búfer | `F3` / `F4` | Local. Búfer interno B. |
| Subir o bajar una página | `Ctrl+Shift+RePág` / `Ctrl+Shift+AvPág` | Revisa la salida anterior. |

Kitty intercepta `Ctrl+flecha` y `F1` a `F4` antes de que lleguen al programa activo. Tenlo en cuenta si sueles usar esas teclas en el editor o para desplazarte por palabras.

## Práctica con tres paneles

1. Abre Kitty en el directorio de un proyecto y ejecuta `pwd`.
2. Pulsa `Ctrl+Shift+Enter` y repite `pwd`. Comprueba que ambos paneles empiezan en la misma ruta. Ejecuta `top` en el segundo.
3. Pulsa `Ctrl+Shift+Enter` otra vez. En el tercer panel ejecuta `date`. Usa `Ctrl+Shift+L` hasta que veas una distribución cómoda.
4. Vuelve a `top` con `Ctrl+flecha`. Pulsa `Ctrl+Shift+Z` para verlo solo, repite para regresar y pulsa `q` para salir de `top`.
5. Escribe `exit` en cada shell que ya no necesites. Para conservar procesos al desconectarte, consulta [los atajos de tmux](windows-terminal.md#tmux). También funcionan en Linux nativo.

## Elegir la dirección de cada división

Con estos dotfiles, `Ctrl+Shift+Enter` deja que el diseño decida dónde colocar el panel. Para elegir la dirección sin modificar tus archivos, abre una instancia de prueba desde una terminal gráfica de Linux.

```bash
kitty -o enabled_layouts=splits,stack \
  -o 'map ctrl+shift+f5 launch --cwd=current --location=vsplit' \
  -o 'map ctrl+shift+f6 launch --cwd=current --location=hsplit'
```

En esa instancia, pulsa `Ctrl+Shift+F5` para crear dos columnas. Con el foco a la derecha, pulsa `Ctrl+Shift+F6` para dividir esa columna en dos filas. Cierra la ventana de prueba para descartar los atajos. Consulta el [diseño Splits de Kitty](https://sw.kovidgoyal.net/kitty/layouts/).

## Comprobar la configuración

Los perfiles [standard y cyber](README.md#perfiles-comunes) colocan [kitty.conf](config/kitty/kitty.conf) y [color.ini](config/kitty/color.ini) juntos en `~/.config/kitty/` fuera de WSL. Añade `--packages` para instalar también Kitty. La [fuente FiraCode Nerd Font Mono](README.md#fuentes) se descarga con los extras completos.

La configuración personal abre Zsh explícitamente, incluso si tu cuenta usa Bash. Comprueba con `command -v zsh` que exista antes de abrir Kitty. Si usas `--shell bash`, el instalador omite los paquetes de Zsh. Puedes elegir `--shell both` sin cambiar la shell de inicio de tu cuenta. La copia opcional para [root](README.md#utilidades-y-configuración-de-root) omite la línea `shell zsh`.

Si los atajos locales no responden, pulsa `Ctrl+Shift+F6` en una ventana normal para consultar la configuración efectiva y revisa la ruta cargada. Si fallan los símbolos, consulta [Prompt y fuentes](Errores.md#prompt-y-fuentes).
