<#
.SYNOPSIS
    Suite de pruebas de humo (smoke tests) para el entorno Docker de ANJPT-OS Gogs.

.DESCRIPTION
    Verifica que:
    - Docker está arriba y el contenedor está en ejecución.
    - Los puertos esperados (3000 HTTP, 10022 SSH) están accesibles.
    - El servidor Gogs responde con HTTP 200.
    - El CSS personalizado cyberpunk.css se sirve correctamente.
    - Los endpoints de la API de Gogs responden.

.NOTES
    Requisitos: Docker Desktop, PowerShell 5.1+
    Uso: .\tests\smoke\Test-Docker.ps1
    Código de salida: 0 = todo OK, 1 = algún fallo.
#>

param(
    [string]$BaseUrl = "http://localhost:3000",
    [string]$ContainerName = "gogs-asociacion-dev",
    [int]$TimeoutSec = 10
)

# --- Helpers de output ---

$script:Passed = 0
$script:Failed = 0

function Write-Pass {
    param([string]$Message)
    Write-Host "  [PASS] $Message" -ForegroundColor Green
    $script:Passed++
}

function Write-Fail {
    param([string]$Message)
    Write-Host "  [FAIL] $Message" -ForegroundColor Red
    $script:Failed++
}

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "==> $Title" -ForegroundColor Cyan
}

# ===================================================
# 1. VERIFICACIÓN DE DOCKER
# ===================================================
Write-Section "1. Estado del daemon Docker"

try {
    $dockerInfo = docker info 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Pass "Docker daemon está activo."
    } else {
        Write-Fail "Docker daemon no responde. Asegúrate de tener Docker Desktop abierto."
    }
} catch {
    Write-Fail "Comando 'docker' no encontrado. Docker no está instalado o no está en el PATH."
}

# ===================================================
# 2. VERIFICACIÓN DEL CONTENEDOR
# ===================================================
Write-Section "2. Estado del contenedor '$ContainerName'"

try {
    $containerStatus = docker inspect --format='{{.State.Status}}' $ContainerName 2>&1
    if ($containerStatus -eq "running") {
        Write-Pass "Contenedor '$ContainerName' está en ejecución."
    } elseif ($containerStatus -match "No such object") {
        Write-Fail "Contenedor '$ContainerName' no existe. Ejecuta: docker compose up -d"
    } else {
        Write-Fail "Contenedor '$ContainerName' existe pero su estado es '$containerStatus' (esperado: running)."
    }
} catch {
    Write-Fail "No se pudo inspeccionar el contenedor: $_"
}

# ===================================================
# 3. ACCESIBILIDAD DE PUERTOS
# ===================================================
Write-Section "3. Puertos de red"

# Puerto 3000 (HTTP)
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $connection = $tcpClient.BeginConnect("localhost", 3000, $null, $null)
    $success = $connection.AsyncWaitHandle.WaitOne(2000, $false)
    $tcpClient.Close()

    if ($success) {
        Write-Pass "Puerto 3000 (HTTP) accesible."
    } else {
        Write-Fail "Puerto 3000 (HTTP) no accesible. Verifica el mapeo de puertos en docker-compose.yml."
    }
} catch {
    Write-Fail "Error comprobando puerto 3000: $_"
}

# Puerto 10022 (SSH)
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $connection = $tcpClient.BeginConnect("localhost", 10022, $null, $null)
    $success = $connection.AsyncWaitHandle.WaitOne(2000, $false)
    $tcpClient.Close()

    if ($success) {
        Write-Pass "Puerto 10022 (SSH) accesible."
    } else {
        # SSH puede no estar siempre activo en dev; es un aviso, no un fallo crítico.
        Write-Host "  [WARN] Puerto 10022 (SSH) no accesible. Puede estar deshabilitado en dev." -ForegroundColor Yellow
    }
} catch {
    Write-Host "  [WARN] No se pudo comprobar puerto 10022: $_" -ForegroundColor Yellow
}

# ===================================================
# 4. ENDPOINTS HTTP DE GOGS
# ===================================================
Write-Section "4. Endpoints HTTP de Gogs"

function Test-Endpoint {
    param(
        [string]$Url,
        [string]$Description,
        [int]$ExpectedStatus = 200,
        [string]$ExpectedContent = $null
    )
    try {
        $response = Invoke-WebRequest -Uri $Url -TimeoutSec $TimeoutSec -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq $ExpectedStatus) {
            if ($ExpectedContent -and $response.Content -notmatch $ExpectedContent) {
                Write-Fail "${Description}: HTTP $($response.StatusCode) pero el contenido no contiene '$ExpectedContent'."
            } else {
                Write-Pass "${Description}: HTTP $($response.StatusCode) OK."
            }
        } else {
            Write-Fail "${Description}: HTTP $($response.StatusCode) (esperado: $ExpectedStatus)."
        }
    } catch [System.Net.WebException] {
        $status = [int]$_.Exception.Response.StatusCode
        if ($status -eq $ExpectedStatus) {
            Write-Pass "${Description}: HTTP $status OK (esperado por diseño)."
        } else {
            Write-Fail "${Description}: Error HTTP $status (esperado: $ExpectedStatus). Detalle: $_"
        }
    } catch {
        Write-Fail "${Description}: No se pudo conectar. ¿Está el servidor arriba? Detalle: $_"
    }
}

# Página de inicio de Gogs
Test-Endpoint -Url "$BaseUrl/" -Description "Página de inicio" -ExpectedContent "ANJPT"

# CSS personalizado cyberpunk servido estáticamente
Test-Endpoint -Url "$BaseUrl/css/cyberpunk.css" -Description "CSS cyberpunk.css" -ExpectedContent "ANJPT-OS"

# Página de login
Test-Endpoint -Url "$BaseUrl/user/login" -Description "Página de login"

# API de versión (no requiere autenticación)
Test-Endpoint -Url "$BaseUrl/api/v1/version" -Description "API: endpoint /version"

# Prometheus metrics (si está habilitado)
# Test-Endpoint -Url "$BaseUrl/metrics" -Description "Prometheus /metrics"

# ===================================================
# 5. VALIDACIÓN DEL VOLUMEN DE DATOS
# ===================================================
Write-Section "5. Integridad del volumen de datos"

$dataPath = Join-Path $PSScriptRoot "..\..\gogs-data"

$requiredPaths = @(
    "gogs\conf\app.ini",
    "gogs\public\css\cyberpunk.css",
    "gogs\templates\inject\head.tmpl",
    "gogs\gogs.db"
)

foreach ($relativePath in $requiredPaths) {
    $fullPath = Join-Path $dataPath $relativePath
    if (Test-Path $fullPath) {
        Write-Pass "Archivo requerido existe: gogs-data\$relativePath"
    } else {
        Write-Fail "Archivo requerido NO existe: gogs-data\$relativePath"
    }
}

# ===================================================
# RESUMEN FINAL
# ===================================================
Write-Host ""
Write-Host "================================================" -ForegroundColor DarkCyan
Write-Host " RESULTADOS: $($script:Passed) pasados, $($script:Failed) fallados." -ForegroundColor White
Write-Host "================================================" -ForegroundColor DarkCyan

if ($script:Failed -gt 0) {
    exit 1
} else {
    Write-Host " Estado del sistema: TODO EN ORDEN." -ForegroundColor Green
    exit 0
}
