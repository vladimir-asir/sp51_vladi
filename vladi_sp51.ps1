# Script de gestión de Active Directory y automatización

# Cargamos el módulo de AD
Import-Module ActiveDirectory

$eleccion = -1

do {
    Clear-Host
    Write-Host " --- Menú de Gestión de Active Directory --- "
    Write-Host " 1. Ver detalles del dominio"
    Write-Host " 2. Generar nueva Unidad Organizativa"
    Write-Host " 3. Listar miembros de una OU"
    Write-Host " 4. Nuevo grupo de seguridad/distribución"
    Write-Host " 5. Nuevo usuario en el sistema"
    Write-Host " 0. Salir del programa"
    $eleccion = Read-Host "Elige una de las opciones"

    switch ($eleccion) {

        # 1. Ver detalles del dominio
        "1" {
            $equipoLocal   = $env:COMPUTERNAME
            $miDominio     = Get-ADDomain
            $totalOUs      = (Get-ADOrganizationalUnit -Filter *).Count
            $totalGrupos   = (Get-ADGroup -Filter *).Count
            $totalUsuarios = (Get-ADUser -Filter *).Count

            Write-Host "1. Ver detalles del dominio"
            Write-Host "Equipo actual      : $equipoLocal"
            Write-Host "Dominio configurado: $($miDominio.DistinguishedName)"
            Write-Host "Cantidad de OUs    : $totalOUs"
            Write-Host "Total de grupos    : $totalGrupos"
            Write-Host "Total de usuarios  : $totalUsuarios"

            Read-Host "Presiona la tecla ENTER para seguir"
        }

        # 2. Generar nueva Unidad Organizativa
        "2" {
            Write-Host "2. Generar nueva Unidad Organizativa"
            $tituloOU  = Read-Host "Indica el nombre para la nueva OU"
            $miDominio = Get-ADDomain
            New-ADOrganizationalUnit -Name $tituloOU -Path $miDominio.DistinguishedName
            Write-Host "La unidad organizativa '$tituloOU' se ha creado con éxito."

            Read-Host "Presiona la tecla ENTER para seguir"
        }

        # 3. Listar miembros de una OU
        "3" {
            Write-Host "3. Listar miembros de una OU"
            $verLista = Read-Host "¿Deseas mostrar todas las Unidades Organizativas actuales? (s/n)"
            if ($verLista -eq "s") {
                $listaOUs = Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
                $listaOUs | ForEach-Object {
                    Write-Host "  $($_.Name)"
                }
                $tituloOU = Read-Host "Escribe el nombre exacto de la OU"
                $rutaOU   = ($listaOUs | Where-Object { $_.Name -eq $tituloOU }).DistinguishedName
            }
            else {
                $rutaOU    = Read-Host "Escribe el nombre exacto de la OU"
                $miDominio = Get-ADDomain
                $rutaOU    = "OU=" + $rutaOU + "," + $miDominio.DistinguishedName
            }

            $elementos = Get-ADObject -Filter * -SearchBase $rutaOU -SearchScope OneLevel | Select-Object Name
            if ($elementos.Count -eq 0) {
                Write-Host "Actualmente no hay elementos dentro de esta OU."
            }
            else {
                $elementos | Format-Table -AutoSize
            }
            Read-Host "Presiona la tecla ENTER para seguir"
        }

        # 4. Nuevo grupo de seguridad/distribución
        "4" {
            Write-Host "4. Nuevo grupo"
            $tituloGrupo = Read-Host "Asigna un nombre al grupo"
            $detalles    = Read-Host "Añade una descripción"

            Write-Host "Selección de Ámbito:"
            Write-Host "  1. Dominio Local (DomainLocal)"
            Write-Host "  2. Global"
            Write-Host "  3. Universal"
            $selAmbito = Read-Host "Elige el número de ámbito (1-3)"
            switch ($selAmbito) {
                "1" { $tipoAmbito = "DomainLocal" }
                "3" { $tipoAmbito = "Universal"   }
                default { $tipoAmbito = "Global"  }
            }

            Write-Host "Tipo de Categoría:"
            Write-Host "  1. Seguridad (Security)"
            Write-Host "  2. Distribución (Distribution)"
            $selCategoria = Read-Host "Elige la categoría (1-2)"
            if ($selCategoria -eq "2") {
                $tipoCategoria = "Distribution"
            }
            else {
                $tipoCategoria = "Security"
            }

            $miDominio = Get-ADDomain
            New-ADGroup -Name $tituloGrupo `
                        -GroupScope $tipoAmbito `
                        -GroupCategory $tipoCategoria `
                        -Description $detalles `
                        -Path $miDominio.DistinguishedName
            Write-Host "El grupo '$tituloGrupo' (Ámbito: $tipoAmbito, Categoría: $tipoCategoria) se ha guardado correctamente."

            Read-Host "Presiona la tecla ENTER para seguir"
        }

        #  5. Nuevo usuario en el sistema
        "5" {
            Write-Host "5. Nuevo usuario"
            $nomUsuario  = Read-Host "Nombre del empleado"
            $apelUsuario = Read-Host "Apellidos del empleado"
            $loginUser   = Read-Host "Identificador de acceso (SamAccountName)"
            $infoAdic    = Read-Host "Breve descripción"
            $correo      = Read-Host "Dirección de email"
            $claveSec    = Read-Host "Introduce la contraseña inicial" -AsSecureString
            $miDominio   = Get-ADDomain

            # Creación del usuario forzando el reseteo de la clave en el primer acceso
            New-ADUser -GivenName $nomUsuario `
                       -Surname $apelUsuario `
                       -Name "$nomUsuario $apelUsuario" `
                       -SamAccountName $loginUser `
                       -UserPrincipalName "$loginUser@$($miDominio.DNSRoot)" `
                       -Description $infoAdic `
                       -EmailAddress $correo `
                       -AccountPassword $claveSec `
                       -Enabled $true `
                       -ChangePasswordAtLogon $true `
                       -Path $miDominio.DistinguishedName

            Write-Host "La cuenta de '$loginUser' ha sido generada con éxito."

            # Listar y asignar a grupo
            $mostrarGrupos = Read-Host "¿Quieres consultar los grupos que hay creados? (s/n)"
            if ($mostrarGrupos -eq "s") {
                Get-ADGroup -Filter * | Select-Object -ExpandProperty Name | ForEach-Object {
                    Write-Host "  $_"
                }
            }
            $grupoDestino = Read-Host "Escribe a qué grupo quieres añadir este usuario"
            Add-ADGroupMember -Identity $grupoDestino -Members $loginUser
            Write-Host "Se ha incluido a '$loginUser' dentro de '$grupoDestino'."

            Read-Host "Presiona la tecla ENTER para seguir"
        }

        # 0. Salir del programa
        "0" {
            Write-Host "Cerrando script. ¡Nos vemos!"
        }

        # Elección incorrecta
        default {
            Write-Host "Valor incorrecto. Por favor, usa un número entre 0 y 5."
            Start-Sleep -Seconds 2
        }
    }

} while ($eleccion -ne "0")