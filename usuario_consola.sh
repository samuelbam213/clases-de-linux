#¡/bin/bash
opcion=""
crear_usuario(){
	echo "ingrese el nombre del usuario"
	read usuario
	sudo useradd -m $usuario -s /bin/bash
}
borrar_un_usuario(){
	echo "borrrar_un_usuario"
	read usuario
	sudo userdel -r "$usuario"
}
agregar_un_grupo() {
	echo "ingrese el nombre del grupo"
	read grupo
	sudo groupadd "$grupo"
}
agregar_un_usuario_un_a_grupo(){
	echo "ingrese el usuario"
	read usuario
	echo "ingrese el grupo"
	read grupo
	sudo usermod -aG "$grupo" "$usuario" 

}
salir(){
	echo "Programa finalizado"
	
}
while [ "$opcion" != "0" ];do
	echo "ingrese una opcion valida"
	echo "1) Crear un usuario "
	echo "2)borrar un usuario"
	echo "3)agregar un grupo"
	echo "4)agregar un usuario a un grupo"
	echo "0)salir"
	read opcion
	case $opcion in
		1)crear_usuario
		;;
		2)borrar_un_usuario
		;;
		3)agregar_un_grupo
		;;
		4)agregar_un_usuario_a_un_grupo
		;;
		0)salir
		;;
	esac
done
