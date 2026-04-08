#!/b
in/bash

crear_usuario(){
    usuario=$(zenity --entry --title="Crear usuario" --text="Ingrese el nombre del usuario:")
    if [ -n "$usuario" ]; then
        sudo useradd -m "$usuario" -s /bin/bash
        zenity --info --text="Usuario creado: $usuario"
    fi
}

borrar_un_usuario(){
    usuario=$(zenity --entry --title="Borrar usuario" --text="Ingrese el nombre del usuario:")
    if [ -n "$usuario" ]; then
        sudo userdel -r "$usuario"
        zenity --info --text="Usuario eliminado: $usuario"
    fi
}

agregar_un_grupo(){
    grupo=$(zenity --entry --title="Agregar grupo" --text="Ingrese el nombre del grupo:")
    if [ -n "$grupo" ]; then
        sudo groupadd "$grupo"
        zenity --info --text="Grupo creado: $grupo"
    fi
}

agregar_un_usuario_a_un_grupo(){
    usuario=$(zenity --entry --title="Agregar usuario a grupo" --text="Ingrese el usuario:")
    grupo=$(zenity --entry --title="Agregar usuario a grupo" --text="Ingrese el grupo:")
    
    if [ -n "$usuario" ] && [ -n "$grupo" ]; then
        sudo usermod -aG "$grupo" "$usuario"
        zenity --info --text="Usuario $usuario agregado al grupo $grupo"
    fi
}

while true; do

opcion=$(zenity --list \
    --title="Gestión de usuarios" \
    --height=300 \
    --width=300 \
    --text="Seleccione una opción:" \
    --radiolist \
    --column="" \
    --column="Opción" \
    TRUE "Crear usuario" \
    FALSE "Borrar usuario" \
    FALSE "Agregar grupo" \
    FALSE "Agregar usuario a grupo" \
    FALSE "Salir")

# Si cancela
if [ $? -ne 0 ]; then
    break
fi

case "$opcion" in
    "Crear usuario")
        crear_usuario
        ;;
    "Borrar usuario")
        borrar_un_usuario
        ;;
    "Agregar grupo")
        agregar_un_grupo
        ;;
    "Agregar usuario a grupo")
        agregar_un_usuario_a_un_grupo
        ;;
    "Salir")
        break
        ;;
esac

done
