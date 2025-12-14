# -----------------------------------------------------------------------------
# CONFIGURACIoN: ESTABLECER CODIFICACIoN UTF-8
# -----------------------------------------------------------------------------
# Esto asegura que los caracteres especiales (acentos, ñ, etc.) se muestren correctamente.
$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8


# -----------------------------------------------------------------------------
# FASE 0: GESTIoN DE PARaMETROS DE ENTRADA
# -----------------------------------------------------------------------------

# $args[0] = Ruta del proyecto
# $args[1] = Nombre del proyecto Django

if ($args.Count -ge 2) {
    # Modo de parametros (No interactivo)
    $RutaUsuario = $args[0]
    $NombreProyecto = $args[1]
    Write-Host "Modo de ejecucion NO INTERACTIVO activado." -ForegroundColor Yellow
    Write-Host "Ruta: $RutaUsuario"
    Write-Host "Proyecto: $NombreProyecto"
    $RequireUserInput = $false
} else {
    # Modo interactivo (Se pedira la ruta y el nombre)
    $RequireUserInput = $true
    Write-Host "Modo de ejecucion INTERACTIVO activado." -ForegroundColor Yellow
}

# -----------------------------------------------------------------------------
# FASE 1: VERIFICAR/CREAR EL DIRECTORIO PRINCIPAL
# -----------------------------------------------------------------------------

do {
    if ($RequireUserInput) {
        # Pedir ruta por teclado solo si estamos en modo interactivo
        $RutaUsuario = Read-Host "Por favor, introduce la ruta COMPLETA del directorio del proyecto:"
    }
    
    # 1. Verificar si la ruta existe/es valida
    if ([string]::IsNullOrWhiteSpace($RutaUsuario)) {
        Write-Warning "La ruta no puede estar vacia."
        $RutaEsValida = $false
        if (-not $RequireUserInput) { break }
        continue
    }

    if (Test-Path $RutaUsuario) {
        $RutaEsValida = $true
        Write-Host "---"
        Write-Host "Directorio del proyecto verificado: '$RutaUsuario'" -ForegroundColor Green
        
    } else {
        Write-Warning "El directorio '$RutaUsuario' no existe. Intentando crearlo..."
        try {
            New-Item -Path $RutaUsuario -ItemType Directory -Force | Out-Null
            $RutaEsValida = $true
            Write-Host "---"
            Write-Host "Directorio creado con exito: '$RutaUsuario'" -ForegroundColor Cyan
        } catch {
            $RutaEsValida = $false
            Write-Error "Error al intentar crear el directorio. Asegurate de tener permisos."
            if (-not $RequireUserInput) { exit 1 }
        }
    }
} while (-not $RutaEsValida -and $RequireUserInput)

if (-not $RutaEsValida) { exit 1 }

# =========================================================
# FASE 2: VENV: VERIFICAR, CREAR Y ACTIVAR
# =========================================================

# Define rutas necesarias
$RutaVenv = Join-Path -Path $RutaUsuario -ChildPath "venv"
$RutaScriptActivacion = Join-Path -Path $RutaVenv -ChildPath "Scripts\Activate.ps1"

Write-Host "---"
Write-Host "Comprobando la existencia del entorno virtual (venv)..."

# 1. COMPROBAR Y CREAR VENV
if (-not (Test-Path $RutaVenv -PathType Container)) {
    
    Write-Warning "El directorio 'venv' NO fue encontrado. Procediendo a crearlo..."
    
    try {
        (python -m venv $RutaVenv)
        Write-Host "Entorno virtual creado con exito en: $RutaVenv" -ForegroundColor Cyan
        
    } catch {
        Write-Error "Error al intentar crear el entorno virtual. Asegurate que Python este en el PATH."
        exit 1
    }
} else {
    Write-Host "El directorio 'venv' ya existe en: $RutaVenv" -ForegroundColor Green
}

# 2. ACTUALIZAR PIP
Write-Host "---"
Write-Host "Actualizando pip a la ultima version..."
try {
    # Suprimir la salida del comando para que solo se muestren los mensajes de PowerShell
    python.exe -m pip install --upgrade pip | Out-Null
    Write-Host "'pip' actualizado correctamente." -ForegroundColor Yellow
} catch {
    Write-Warning "Advertencia: No se pudo actualizar pip."
}


# 3. ACTIVAR EL ENTORNO
Write-Host "---"
Write-Host "Activando el entorno virtual..."

try {
    # Activa el script en el ambito actual de PowerShell.
    . $RutaScriptActivacion
    
    if ($env:VIRTUAL_ENV) {
        Write-Host "Entorno virtual '$($RutaVenv | Split-Path -Leaf)' ACTIVADO correctamente." -ForegroundColor Green
    } 
    
} catch {
    Write-Error "Error al activar el entorno. Ejecucion manual requerida: . $RutaScriptActivacion"
}

# =========================================================
# FASE 3: INSTALACIoN Y REQUISITOS
# =========================================================

# Cambiar al directorio del proyecto
Set-Location -Path $RutaUsuario

Write-Host "---"
Write-Host "Creando requirements.txt e instalando Django..."

$RutaRequirements = Join-Path -Path $RutaUsuario -ChildPath "requirements.txt"
$ContenidoRequirements = "django==5.2.7"

try {
    Set-Content -Path $RutaRequirements -Value $ContenidoRequirements
    Write-Host "Creado requirements.txt con '$ContenidoRequirements'." -ForegroundColor Yellow
    
    Write-Host "Ejecutando pip install -r requirements.txt..."
    pip install -r .\requirements.txt | Out-Null
    
    Write-Host "---"
    Write-Host "Instalacion de Django completada con exito." -ForegroundColor Green
} catch {
    Write-Error "Error durante la instalacion de Django. Verifique la conexion a Internet."
    exit 1
}

# =========================================================
# FASE 4: CREACIoN DEL PROYECTO DJANGO
# =========================================================

if ($RequireUserInput) {
    # 1. Solicitar el nombre del proyecto si es modo interactivo
    do {
        $NombreProyecto = Read-Host "Por favor, introduce el NOMBRE del proyecto Django (ej. MiSitioWeb):"
        if ([string]::IsNullOrEmpty($NombreProyecto)) {
            Write-Warning "El nombre del proyecto no puede estar vacio."
        }
    } while ([string]::IsNullOrEmpty($NombreProyecto))
}

# 2. Verificar el nombre (necesario tambien para modo no interactivo)
if ([string]::IsNullOrWhiteSpace($NombreProyecto)) {
    Write-Error "El nombre del proyecto no fue proporcionado. Finalizando."
    exit 1
}

Write-Host "Creando el proyecto Django '$NombreProyecto'..."

# 3. Ejecutar django-admin startproject
try {
    django-admin startproject $NombreProyecto
    
    Write-Host "---"
    Write-Host "Proyecto '$NombreProyecto' inicializado con exito en: $RutaUsuario\$NombreProyecto" -ForegroundColor Cyan
    Write-Host "--------------------------------------------------------"
} catch {
    Write-Error "Error al ejecutar 'django-admin startproject'. ¿Se instalo Django correctamente?"
    exit 1
}