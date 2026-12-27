# GNU nano en Kali y Debian

**Para editar y salir**, abre `nano notas.txt`, escribe el texto, pulsa `Ctrl+O` y confirma el nombre con `Enter`. Cuando Nano indique que guardó el archivo, pulsa `Ctrl+X`.

## Atajos de teclado

En la barra inferior, `^` significa `Ctrl` y `M-` significa `Alt`. Por ejemplo, `^O` es `Ctrl+O` y `M-U` es `Alt+U`. Si la terminal intercepta `Alt+U`, pulsa `Esc`, suéltala y pulsa `u`.

| Acción | Atajo | Detalle |
| --- | --- | --- |
| Abrir la ayuda | `Ctrl+G` | Dentro de la ayuda, pulsa `Ctrl+X` para volver al texto. |
| Guardar con un nombre | `Ctrl+O` | Acepta el nombre actual con `Enter` o escribe otro. |
| Cerrar el archivo | `Ctrl+X` | Si hay cambios, elige si quieres guardarlos. |
| Cancelar una pregunta | `Ctrl+C` | Al editar texto muestra la posición del cursor. |
| Ir al inicio o final de la línea | `Ctrl+A` / `Ctrl+E` | Útil con líneas largas. |
| Ir a una línea | `Alt+G` | Escribe el número y pulsa `Enter`. |
| Buscar | `Ctrl+F` o `Ctrl+W` según la versión | Comprueba qué tecla figura junto a «Buscar». |
| Reemplazar | `Alt+R` | Escribe el texto original, confirma y escribe el nuevo. |
| Empezar o cancelar una selección | `Alt+A` | Extiende la selección con las flechas. |
| Copiar o cortar | `Alt+6` / `Ctrl+K` | Sin selección, actúa sobre la línea completa. |
| Pegar | `Ctrl+U` | Inserta el contenido del búfer interno de Nano. |
| Deshacer o rehacer | `Alt+U` / `Alt+E` | Puedes repetir la acción. |
| Mostrar u ocultar números de línea | `Alt+N` | Cambia la vista durante la sesión. |

Consulta la [referencia de GNU nano](https://www.nano-editor.org/dist/latest/cheatsheet.html). Si los atajos difieren, usa la ayuda de tu versión. Para pegar desde otra aplicación en [Kitty](kitty.md) o [Windows Terminal](windows-terminal.md), usa `Ctrl+Shift+V`.

## Práctica con una copia de texto

1. Ejecuta `nano` sin argumentos para abrir un documento vacío.
2. Escribe `uno dos` y pulsa `Ctrl+A` para ir al principio.
3. Pulsa `Alt+A` y avanza tres veces con `→`. Debe quedar marcado solo `uno`. Pulsa `Alt+6` para copiarlo.
4. Pulsa `Ctrl+E`, añade un espacio y pulsa `Ctrl+U`. La línea debe decir `uno dos uno`.
5. Deshaz el pegado con `Alt+U` y recupéralo con `Alt+E`. Pulsa `Ctrl+X` y responde **No** para descartar la práctica.

## Comprobar la configuración

Los [tres perfiles](README.md#perfiles-comunes) instalan [home/nanorc](home/nanorc) en `~/.nanorc`, también en WSL. Con `--packages` solicitan además el editor. El archivo activa el ratón, los números de línea y el ajuste visual de líneas largas. Cada tabulación ocupa hasta cuatro columnas. Las reglas de resaltado se leen de `/usr/share/nano/*.nanorc`.

Desde la raíz del repositorio, abre `nano -v install.sh` en modo de lectura. Fíjate en los números y el resaltado. Sal con `Ctrl+X` y compara con `nano -I -v install.sh`. La segunda sesión omite los archivos de configuración. Consulta las [opciones de nanorc](https://www.nano-editor.org/dist/latest/nanorc.5.html) para interpretar cada ajuste.
