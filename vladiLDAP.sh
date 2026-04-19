#!/bin/bash

# Parámetros principales del directorio LDAP
BASE_DN="dc=vladimir2026,dc=ldap"
LDAP_ADMIN="cn=admin,$BASE_DN"

echo "--- GESTIÓN DE DIRECTORIO LDAP ---"
echo " 1) Borrar dirección de correo de un usuario"
echo " 2) Actualizar correo electrónico"
echo " 3) Consultar directorio"
echo " 0) Salir del programa"
echo "----------------------------------"

read -p "Indica el número de la acción que deseas realizar: " SELECCION

case $SELECCION in

    1) 
        echo "[Opción 1: Eliminación de correo]"
        read -p "Escribe el UID del usuario a modificar: " NOMBRE_USR
        
        # Se genera un archivo LDIF temporal con la instrucción delete
        echo -e "dn: uid=$NOMBRE_USR,ou=Alumnado,$BASE_DN\nchangetype: modify\ndelete: mail" > peticion.ldif
        
        ldapmodify -x -D "$LDAP_ADMIN" -W -f peticion.ldif
        rm peticion.ldif # Limpieza del archivo temporal
        ;;

    2)
        echo "[Opción 2: Actualización de correo]"
        read -p "Escribe el UID del usuario a modificar: " NOMBRE_USR
        read -p "Introduce la nueva dirección email: " NUEVO_EMAIL
        
        # Se genera un archivo LDIF temporal con la instrucción replace
        echo -e "dn: uid=$NOMBRE_USR,ou=Alumnado,$BASE_DN\nchangetype: modify\nreplace: mail\nmail: $NUEVO_EMAIL" > peticion.ldif
        
        ldapmodify -x -D "$LDAP_ADMIN" -W -f peticion.ldif
        rm peticion.ldif
        ;;

    3)
        echo "[Opción 3: Búsqueda de usuarios]"
        echo "  A. Ver datos de un usuario concreto."
        echo "  B. Mostrar todo el alumnado (nombre y email)."
        read -p "Elige una opción de búsqueda [A/B]: " TIPO_BUSQUEDA
        
        # Convertimos la entrada a minúscula por comodidad
        TIPO_BUSQUEDA=$(echo "$TIPO_BUSQUEDA" | tr '[:upper:]' '[:lower:]')

        if [ "$TIPO_BUSQUEDA" = "a" ]; then
            read -p "UID del usuario que quieres buscar: " NOMBRE_USR
            ldapsearch -x -LLL -b "$BASE_DN" "(uid=$NOMBRE_USR)"
            
        elif [ "$TIPO_BUSQUEDA" = "b" ]; then
            echo "--- Mostrando listado de usuarios ---"
            # Se filtran los resultados para mostrar únicamente las líneas que empiezan por cn: o mail:
            ldapsearch -x -LLL -b "$BASE_DN" "(objectClass=inetOrgPerson)" cn mail | grep -E "^(cn|mail):"
            
        else
            echo "Error: La letra introducida no es válida."
        fi
        ;;

    0)
        echo "Cerrando el menú..."
        exit 0
        ;;

    *)
        echo "Error: Opción numérica incorrecta."
        exit 1
        ;;
esac