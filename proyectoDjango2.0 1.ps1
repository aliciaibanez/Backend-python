# -----------------------------------------------------------------------------
# CONFIGURACIoN: ESTABLECER CODIFICACIoN UTF-8
# -----------------------------------------------------------------------------
# Esto asegura que los caracteres especiales (acentos, ñ, etc.) se muestren correctamente.
$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8


# -----------------------------------------------------------------------------
# FASE 0: GESTIoN DE PARaMETROS DE ENTRADA
# -----------------------------------------------------------------------------

# Funcion para mostrar la ayuda del script
function Show-Help {
    Write-Host "--- SINTAXIS Y PaRAMETROS DEL SCRIPT ---" -ForegroundColor Yellow
    Write-Host "Este script automatiza la creacion de un entorno virtual (venv) y un proyecto Django."
    Write-Host ""
    
    Write-Host "  Ejecucion con 2 o 3 parametros:" -ForegroundColor Cyan
    Write-Host "    .\proyectoDjango.ps1 <Ruta_Proyecto> <Nombre_Proyecto> [Nombre_Aplicacion]"
    Write-Host ""
        
    Write-Host "PaRAMETROS POSICIONALES:" -ForegroundColor White
    Write-Host "  [0] Ruta_Proyecto:    La ruta completa donde se creara el directorio del proyecto."
    Write-Host "  [1] Nombre_Proyecto:  El nombre que se le dara al proyecto Django (contiene manage.py)."
    Write-Host "  [2] Nombre_Aplicacion: (OPCIONAL) El nombre de la primera app que se creara (ej. 'blog')."
    Write-Host ""
}


# 1. Verificar si se solicita la ayuda
if ($args.Count -ge 1 -and $args[0] -ieq "/?") {
    Show-Help
    exit 0 # Salir despues de mostrar la ayuda
}

# 2. Verificar el numero minimo de parametros para el modo NO INTERACTIVO
if ($args.Count -lt 2) {
    Write-Host "ERROR: Se requieren al menos dos parametros posicionales (Ruta y Nombre del Proyecto)." -ForegroundColor Red
    Show-Help
    exit 1 # Terminar con error
}

# Asignar parametros
$RutaUsuario = $args[0]
$NombreProyecto = $args[1]

# Asignar aplicacion (opcional)
if ($args.Count -ge 3) {
    $NombreApp = $args[2]
    Write-Host "Aplicacion (parametro): $NombreApp"
} else {
    $NombreApp = "" # Asegurar que la variable no esta indefinida
}

Write-Host "Modo de ejecucion NO INTERACTIVO activado." -ForegroundColor Yellow
Write-Host "Ruta: $RutaUsuario"
Write-Host "Proyecto: $NombreProyecto"


# -----------------------------------------------------------------------------
# FASE 1: VERIFICAR/CREAR EL DIRECTORIO PRINCIPAL
# -----------------------------------------------------------------------------

# 1. Verificar si la ruta existe/es valida
if ([string]::IsNullOrWhiteSpace($RutaUsuario)) {
    Write-Error "La Ruta_Proyecto no puede estar vacia."
    exit 1
}

if (Test-Path $RutaUsuario) {
    Write-Host "---"
    Write-Host "Directorio del proyecto verificado: '$RutaUsuario'" -ForegroundColor Green
    
} else {
    Write-Warning "El directorio '$RutaUsuario' no existe. Intentando crearlo..."
    try {
        New-Item -Path $RutaUsuario -ItemType Directory -Force | Out-Null
        Write-Host "---"
        Write-Host "Directorio creado con exito: '$RutaUsuario'" -ForegroundColor Cyan
    } catch {
        Write-Error "Error al intentar crear el directorio. Asegurate de tener permisos."
        exit 1
    }
}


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
Write-Host "--- Iniciando Verificacion y Actualizacion de Pip ---" -ForegroundColor Cyan

# 1. Ejecutar el comando pip para obtener la lista de paquetes desactualizados
Write-Host "Ejecutando 'pip list --outdated'..."

# El resultado se captura y se filtra para buscar 'pip'
$OutdatedPip = pip list --outdated | Select-String -Pattern "pip"

# 2. Verificar si el resultado contiene una linea para pip (indicando desactualizacion)
if ($OutdatedPip) {
	
	Write-Host ""
	Write-Host "¡Advertencia! Se detecto que pip esta desactualizado." -ForegroundColor Yellow
	Write-Host "Detalles:" -ForegroundColor Yellow
	# Mostrar la linea de salida de pip, que contiene la version actual y la nueva
	$OutdatedPip.ToString() | Write-Host -ForegroundColor Yellow

	# 3. Ejecutar el comando de actualizacion
	Write-Host ""
	Write-Host "Iniciando la actualizacion de pip..." -ForegroundColor Green
	
	# El comando estandar para actualizar pip
	# Utilizamos 'python -m pip' para asegurar que se usa el interprete correcto
	try {
		# Se utiliza el comando directo de Windows (CMD) 'cmd /c' para asegurar la ejecucion correcta
		# en algunos entornos de PowerShell, aunque 'python -m pip' suele funcionar directamente.
		& python -m pip install --upgrade pip
		
		# 4. Verificar el exito
		Write-Host ""
		Write-Host "Pip se ha actualizado exitosamente." -ForegroundColor Green
	}
	catch {
		Write-Host "ERROR al intentar actualizar pip. Verifica tu instalacion de Python y permisos." -ForegroundColor Red
		Write-Error $_
	}

} else {
	# Si Select-String no devuelve nada, pip esta actualizado
	Write-Host "Pip ya esta en su ultima version. No se requiere actualizacion." -ForegroundColor Green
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

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# URI de la API de PyPI para el paquete Django
$pypiUri = "https://pypi.org/pypi/Django/json"

# Realizar la solicitud web y convertir la respuesta JSON
$djangoInfo = Invoke-RestMethod -Uri $pypiUri

# Obtener la version mas reciente
$latestVersion = $djangoInfo.info.version

# Mostrar el resultado
Write-Host "La ultima version de Django segun PyPI es: $($latestVersion)"

$RutaRequirements = Join-Path -Path $RutaUsuario -ChildPath "requirements.txt"
$ContenidoRequirements = "django==$($latestVersion)"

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

# 1. Verificar el nombre del proyecto
if ([string]::IsNullOrWhiteSpace($NombreProyecto)) {
    Write-Error "El nombre del proyecto no fue proporcionado. Finalizando."
    exit 1
}

Write-Host "Creando el proyecto Django '$NombreProyecto'..."

# 2. Ejecutar django-admin startproject
try {
    django-admin startproject $NombreProyecto
    
    Write-Host "---"
    Write-Host "Proyecto '$NombreProyecto' inicializado con exito en: $RutaUsuario\$NombreProyecto" -ForegroundColor Cyan
    Write-Host "--------------------------------------------------------"
} catch {
    Write-Error "Error al ejecutar 'django-admin startproject'. ¿Se instalo Django correctamente?"
    exit 1
}
# =========================================================
# FASE 5: CREACIoN DE APLICACIoN DJANGO (OPCIONAL)
# =========================================================

# Cambiar al directorio del proyecto principal (donde esta manage.py)
$RutaProyectoPrincipal = Join-Path -Path $RutaUsuario -ChildPath $NombreProyecto

Set-Location -Path $RutaProyectoPrincipal


if (-not [string]::IsNullOrWhiteSpace($NombreApp)) {
    
    $RutaApp = Join-Path -Path $RutaProyectoPrincipal -ChildPath $NombreApp
    
    # 1. Verificar si la aplicacion ya existe
    if (Test-Path $RutaApp -PathType Container) {
        Write-Warning "---"
        Write-Warning "El directorio de la aplicacion '$NombreApp' ya existe. Omitiendo la creacion."
    } else {
        
        Write-Host "---"
        Write-Host "Creando la aplicacion Django '$NombreApp'..."
        
        # 2. Ejecutar python manage.py startapp
        try {
            # Se usa 'python manage.py' ya que Set-Location nos situa donde esta manage.py
            python manage.py startapp $NombreApp | Out-Null
            
			# Crea el archivo urls.py
			New-Item -Path $RutaApp\urls.py -ItemType File   | Out-Null
			Write-Host "Archivo urls.py creado con exito." -ForegroundColor Green
            Write-Host "--------------------------------------------------------"
			#Crea el Templates de la App
			$RutaTemplates = Join-Path -Path $RutaApp -ChildPath "templates"
			New-Item -Path $RutaTemplates -ItemType Directory -Force  | Out-Null
			$RutaTemplatesApp = Join-Path -Path $RutaTemplates -ChildPath $NombreApp
			New-Item -Path $RutaTemplatesApp -ItemType Directory -Force  | Out-Null
			Write-Host "Directorios de plantilla necesarios para '$NombreApp' creados con exito." -ForegroundColor Green
            Write-Host "--------------------------------------------------------"
            
			Set-Location -Path $RutaProyectoPrincipal
			
            Write-Host "Aplicacion '$NombreApp' creada con exito en: $RutaApp" -ForegroundColor Green
            Write-Host "--------------------------------------------------------"
            Write-Host "¡Recuerda añadir '$NombreApp' a INSTALLED_APPS en settings.py!" -ForegroundColor Yellow
        } catch {
            Write-Error "Error al ejecutar 'python manage.py startapp'. ¿Se creo el proyecto correctamente?"
            # No se hace 'exit 1' ya que el proyecto ya fue creado.
        }
    }
}