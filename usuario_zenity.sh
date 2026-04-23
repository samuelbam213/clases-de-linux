#!/bin/bash

# =====================================================
# PANEL ADMINISTRACIÓN LINUX (ZENITY)
# =====================================================

# ---------------- VARIABLES GLOBALES ----------------
APP_NAME="Panel Admin Linux"
LOG_FILE="/tmp/panel_admin.log"
PASS_SUDO=""

# ---------------- FUNCIONES BASE ----------------

log_evento() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

mostrar_error() {
    zenity --error --title="$APP_NAME" --text="$1"
    log_evento "ERROR: $1"
}

mostrar_info() {
    zenity --info --title="$APP_NAME" --text="$1"
    log_evento "INFO: $1"
}

validar_permisos() {
    if [ -z "$PASS_SUDO" ]; then
        PASS_SUDO=$(zenity --password --title="🔐 Permisos requeridos")
        [ -z "$PASS_SUDO" ] && return 1

        if ! echo "$PASS_SUDO" | sudo -S -v &>/dev/null; then
            mostrar_error "Contraseña incorrecta"
            PASS_SUDO=""
            return 1
        fi
    fi
    return 0
}

ejecutar_sudo() {
    echo "$PASS_SUDO" | sudo -S "$@"
}

# ---------------- VALIDACIONES ----------------

existe_usuario() {
    id "$1" &>/dev/null
}

existe_grupo() {
    getent group "$1" >/dev/null
}

es_grupo_protegido() {
    case "$1" in
        root|sudo|adm|wheel) return 0 ;;
        *) return 1 ;;
    esac
}

# ---------------- USUARIOS ----------------

crear_usuario() {
    usuario=$(zenity --entry --title="👤 Crear usuario" --text="Nombre:")
    [ -z "$usuario" ] && return

    existe_usuario "$usuario" && {
        mostrar_error "El usuario ya existe"
        return
    }

    password=$(zenity --password --title="🔑 Contraseña")
    [ -z "$password" ] && return

    grupo=$(zenity --list \
        --title="👥 Seleccionar grupo" \
        --column="Grupo" \
        "programadores" \
        "administradores")

    [ -z "$grupo" ] && return

    validar_permisos || return

    ejecutar_sudo useradd -m -s /bin/bash -g "$grupo" "$usuario" &&
    echo "$usuario:$password" | ejecutar_sudo chpasswd

    mostrar_info "Usuario creado: $usuario"
}

borrar_usuario() {
    usuario=$(awk -F: '$3>=1000 {print $1}' /etc/passwd | \
        zenity --list --title="🗑️ Borrar usuario" --column="Usuarios")

    [ -z "$usuario" ] && return

    zenity --question --text="¿Eliminar $usuario?" || return

    validar_permisos || return
    ejecutar_sudo userdel -r "$usuario"

    mostrar_info "Usuario eliminado"
}

# ---------------- GRUPOS ----------------

crear_grupo() {
    grupo=$(zenity --entry --title="👥 Crear grupo" --text="Nombre del grupo:")
    [ -z "$grupo" ] && return

    existe_grupo "$grupo" && {
        mostrar_error "El grupo ya existe"
        return
    }

    validar_permisos || return
    ejecutar_sudo groupadd "$grupo"

    mostrar_info "Grupo creado: $grupo"
}

borrar_grupo() {
    grupo=$(cut -d: -f1 /etc/group | \
        zenity --list --title="❌ Borrar grupo" --column="Grupos")

    [ -z "$grupo" ] && return

    es_grupo_protegido "$grupo" && {
        mostrar_error "Grupo protegido"
        return
    }

    zenity --question --text="¿Eliminar grupo $grupo?" || return

    validar_permisos || return
    ejecutar_sudo groupdel "$grupo"

    mostrar_info "Grupo eliminado"
}

# ---------------- CARPETAS ----------------

crear_carpeta() {
    carpeta=$(zenity --entry --title="📁 Crear carpeta" --text="Ruta:")
    [ -z "$carpeta" ] && return

    validar_permisos || return
    ejecutar_sudo mkdir -p "$carpeta"

    mostrar_info "Carpeta creada"
}

asignar_grupo_carpeta() {
    carpeta=$(zenity --file-selection --directory --title="📂 Seleccionar carpeta")
    grupo=$(zenity --list --title="🔐 Grupo" --column="Grupo" "programadores" "administradores")

    [ -z "$carpeta" ] || [ -z "$grupo" ] && return

    validar_permisos || return

    if [ "$grupo" = "programadores" ]; then
        ejecutar_sudo chown root:programadores "$carpeta"
        ejecutar_sudo chmod 2770 "$carpeta"
    else
        ejecutar_sudo chown root:administradores "$carpeta"
        ejecutar_sudo chmod 700 "$carpeta"
    fi

    mostrar_info "Permisos asignados"
}

# ---------------- LISTADO ----------------

listar_usuarios() {
    datos=""

    while IFS=: read -r u _ uid _ _ home shell; do
        [ "$uid" -ge 1000 ] || continue
        grupos=$(id -nG "$u")

        datos+="$u|$grupos\n"
    done < /etc/passwd

    echo -e "$datos" | zenity --list \
        --title="📋 Usuarios" \
        --column="Usuario" \
        --column="Grupos" \
        --separator="|"
}

# ---------------- SAMBA ----------------

gestionar_samba() {
    carpeta=$(zenity --file-selection --directory --title="🌐 Carpeta Samba")
    nombre=$(zenity --entry --title="Nombre del recurso")

    [ -z "$carpeta" ] || [ -z "$nombre" ] && return

    validar_permisos || return

    ejecutar_sudo bash -c "cat >> /etc/samba/smb.conf <<EOF

[$nombre]
path = $carpeta
browseable = yes
read only = no
create mask = 0770
directory mask = 2770
EOF"

    ejecutar_sudo systemctl restart smbd

    mostrar_info "Compartido en red: \\\\$(hostname)\\$nombre"
}

# ---------------- MENÚ ----------------

menu_principal() {
    zenity --list \
        --title="⚙️ $APP_NAME" \
        --width=600 --height=500 \
        --column="ID" --column="Acción" \
        "1" "👤 Agregar usuario" \
        "2" "👥 Crear grupo" \
        "3" "🗑️ Borrar usuario" \
        "4" "❌ Borrar grupo" \
        "5" "📁 Crear carpeta" \
        "6" "🔐 Asignar grupo a carpeta" \
        "7" "📋 Listar usuarios" \
        "8" "🌐 Compartir en Samba" \
        "9" "🚪 Salir" \
        --hide-column=1
}

# ---------------- LOOP PRINCIPAL ----------------

while true; do
    opcion=$(menu_principal)

    case "$opcion" in
        "1") crear_usuario ;;
        "2") crear_grupo ;;
        "3") borrar_usuario ;;
        "4") borrar_grupo ;;
        "5") crear_carpeta ;;
        "6") asignar_grupo_carpeta ;;
        "7") listar_usuarios ;;
        "8") gestionar_samba ;;
        "9"|"" ) break ;;
    esac
done
