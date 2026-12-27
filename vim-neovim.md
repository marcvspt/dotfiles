# Vim y Neovim en Kali y Debian

**Para escribir, guardar y salir**, abre `nvim notas.txt`, pulsa `i` y escribe. Pulsa `Esc` para volver al modo normal, escribe `:wq` y pulsa `Enter`. Para hacer lo mismo con Vim aunque tengas los alias de dotfiles, abre `command vim notas.txt`.

## Atajos de teclado

En **modo normal** las teclas ejecutan acciones. En **inserción** escribes texto y en **visual** lo seleccionas. Empieza cada fila en modo normal. Pulsa las letras de `gg` o `yy` una tras otra. Confirma las órdenes que empiezan por `:` o `/` con `Enter`.

| Acción | Teclas | Detalle |
| --- | --- | --- |
| Insertar texto | `i` / `a` | Escribe antes o después del carácter actual. |
| Abrir una línea | `o` / `O` | Entra en inserción debajo o encima de la línea actual. |
| Mover el cursor | `h` `j` `k` `l` | Izquierda, abajo, arriba y derecha. También sirven las flechas. |
| Avanzar o retroceder por palabras | `w` / `b` | Prueba `3w` para avanzar tres palabras. |
| Ir al principio o final de línea | `0` / `$` | El primero es un cero. |
| Ir al principio o final del archivo | `gg` / `G` | Para ir a la línea 20 usa `20G`. |
| Buscar | `/texto` | Repite con `n` o retrocede con `N`. |
| Seleccionar | `v` / `V` | Por caracteres o líneas. Mueve el cursor y pulsa `y` para copiar o `d` para cortar. |
| Copiar o cortar una línea | `yy` / `dd` | Con `3yy` copias tres líneas desde la actual. |
| Pegar una línea | `p` / `P` | Debajo o encima de la actual. |
| Deshacer o rehacer | `u` / `Ctrl+R` | Pulsa antes `Esc` si estabas escribiendo. |
| Guardar | `:w` | Continúa en el editor. |
| Cerrar la ventana activa | `:q` | Si hay cambios pendientes, usa `:wq` para guardarlos al salir. |
| Salir sin guardar | `:q!` | Descarta los cambios si es la última vista del documento. |

Consulta las referencias de [Vim](https://vimhelp.org/quickref.txt.html) y [Neovim](https://neovim.io/doc/user/quickref/). Para ver la ayuda de una acción dentro del editor, prueba `:help yy` y cierra la ayuda con `:q`.

## Práctica con dos vistas del mismo texto

1. Abre `command vim -u NONE -N` o `nvim --clean` para practicar sin tus ajustes personales y sin abrir ningún archivo.
2. Pulsa `i`, escribe `primera`, pulsa `Enter`, escribe `segunda` y pulsa `Esc`.
3. Escribe `:vsplit` y pulsa `Enter`. Verás el mismo documento en dos columnas. Para dividir en filas se usa `:split`.
4. Pulsa `gg`, luego `yy`, después `G` y por último `p`. Ambas vistas deben mostrar `primera`, `segunda` y `primera` en líneas separadas.
5. Pulsa `Ctrl+W`, suelta ambas teclas y pulsa `w` para cambiar de vista. Pulsa `u` y comprueba que desaparezca la tercera línea en ambas.
6. Cierra una vista con `:q` y descarta el documento de práctica con `:q!`. Confirma cada orden con `Enter`.

## Comprobar qué editor se abre

Los [tres perfiles](README.md#perfiles-comunes) solicitan Vim y Neovim con `--packages`, también en WSL. Si están activos los [alias compartidos](opt/dotfiles/aliases.sh) y existe `nvim`, tanto `vi` como `vim` abren Neovim. Compruébalo en Bash o Zsh.

```bash
type -a vi vim nvim
```

Si aparece un alias, `command vim` permite abrir el ejecutable de Vim en esa sesión. La [preferencia del sistema](README.md#preferencias-del-sistema) `--default-vi nvim` afecta a la alternativa de `vi` en la familia APT. Para distinguirla de los alias, consulta [Preferencias del sistema](Errores.md#preferencias-del-sistema).

## Comprobar la configuración

- **Vim** carga [home/vimrc](home/vimrc) desde `~/.vimrc`. Abre `command vim` y ejecuta `:set number? tabstop? shiftwidth? expandtab?`. Debes ver `number`, `tabstop=4`, `shiftwidth=4` y `expandtab`. La barra de estado muestra la ruta, el formato, el tipo de archivo y la posición.
- **Neovim** usa su propia configuración. Ejecuta `:echo stdpath('config')` para localizarla y `:scriptnames` para ver los archivos cargados. Los [extras completos](README.md#herramientas-externas-y-versiones) ofrecen NvChad Starter y respetan un [directorio personal existente](Errores.md#extras-y-versiones) en `~/.config/nvim`. El primer inicio puede descargar complementos y algunos atajos pueden variar.
