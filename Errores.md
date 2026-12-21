# Errores y soluciones

Para las configuraciones generales consulte el [README](README.md).

- [Errores y soluciones](#errores-y-soluciones)
  - [No funciona correctamente el PATH](#no-funciona-correctamente-el-path)
  - [Configuración para una máquina virtual](#configuración-para-una-máquina-virtual)
  - [Comando `bat` no funciona](#comando-bat-no-funciona)
  - [Problemas con la hora y fecha](#problemas-con-la-hora-y-fecha)
  - [Virtual Box modo oscuro](#virtual-box-modo-oscuro)

## No funciona correctamente el PATH

Comprueba que exista `/opt/dotfiles/$UID/init.sh` y abre otra terminal. Los módulos usan `$HOME` y solo agregan directorios existentes. Revisa `command -v nombre` y ejecuta `bash install.sh --doctor` desde el repositorio para localizar archivos pendientes.

## Configuración para una máquina virtual

Si no funciona el compartir clip-board, las carpetas compartidas o el reajuste de ventana instalar para Hipervisor *VirtualBox* usando las `vbox-guest-utils`:


```bash
sudo mount /dev/cdrom /mnt
cd /mnt
sudo ./VBoxLinuxAdditions.run
sudo adduser user vboxsf
sudo reboot now
```

Para Hipervisor *VMWare*:


```bash
sudo apt update -y
sudo apt install -y open-vm-tools open-vm-tools-desktop
```


## Comando `bat` no funciona

Comprueba `command -v bat` y `command -v batcat`. Los [alias compartidos](opt/dotfiles/aliases.sh) detectan ambos ejecutables. Si desactivaste `ENABLE_ALIASES`, utiliza el nombre que devuelva la comprobación.


## Problemas con la hora y fecha

Podemos consultar esta [guia](https://www.cyberciti.biz/faq/howto-set-date-time-from-linux-command-prompt/) para resolverlo, pero es posible solucionar con esta linea:

```bash
sudo timedatectl set-ntp true
```

## Virtual Box modo oscuro

```bash
sudo apt install -y adwaita-qt
cp /usr/share/applications/virtualbox.desktop ~/.local/share/applications/virtualbox-dark.desktop
```

Añadir esta linea en el `virtualbox-dark.desktop`:

```desktop
###
Exec=env QT_STYLE_OVERRIDE=adwaita-dark VirtualBox %U
###
```
