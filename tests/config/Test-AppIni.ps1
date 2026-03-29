<#
.SYNOPSIS
    Valida el fichero app.ini activo contra las reglas de configuración de ANJPT-OS.

.DESCRIPTION
    Verifica que el archivo de configuración activo de Gogs (en gogs-data/gogs/conf/app.ini):
    - Existe y tiene el formato INI correcto.
    - Las secciones y claves mínimas requeridas están presentes.
    - La clave INSTALL_LOCK está activada (instalación completada).
    - La base de datos SQLite está configurada y su archivo .db existe.
    - El tipo de base de datos es sqlite3 (el modo de este entorno).
    - El SECRET_KEY no está vacío.
    - Advierte sobre configuraciones inseguras para producción.
    - Advierte sobre credenciales de ejemplo que no deben usarse en producción.

.NOTES
    Uso: .\tests\config\Test-AppIni.ps1
    No requiere ningún módulo externo.
#>

param(
    [string]$IniPath = (Join-Path $PSScriptRoot "..\..\gogs-data\gogs\conf\app.ini")
)

$script:Passed = 0
$script:Failed = 0
$script:Warned = 0

function Write-Pass { param([string]$M) Write-Host "  [PASS] $M" -ForegroundColor Green; $script:Passed++ }
function Write-Fail { param([string]$M) Write-Host "  [FAIL] $M" -ForegroundColor Red; $script:Failed++ }
function Write-Warn { param([string]$M) Write-Host "  [WARN] $M" -ForegroundColor Yellow; $script:Warned++ }
function Write-Section { param([string]$T) Write-Host ""; Write-Host "==> $T" -ForegroundColor Cyan }

# ===================================================
# CARGA DEL ARCHIVO INI
# ===================================================
Write-Section "Cargando app.ini"

if (-not (Test-Path $IniPath)) {
    Write-Fail "No se encontró app.ini en: $IniPath"
    Write-Host "  Arranca el contenedor al menos una vez ('docker compose up -d') para que Gogs genere este archivo." -ForegroundColor DarkYellow
    exit 1
}

# Parser INI manual. Lee secciones [section] y pares clave=valor.
$iniData = @{}
$currentSection = "DEFAULT"
foreach ($line in (Get-Content -Path $IniPath -Encoding UTF8)) {
    $line = $line.Trim()
    if ($line -match '^\[(.+)\]$') {
        $currentSection = $Matches[1].ToLower()
        if (-not $iniData.ContainsKey($currentSection)) {
            $iniData[$currentSection] = @{}
        }
    }
    elseif ($line -match '^([^#;=]+?)\s*=\s*(.*)$') {
        $key = $Matches[1].Trim().ToLower()
        $value = $Matches[2].Trim()
        if (-not $iniData.ContainsKey($currentSection)) {
            $iniData[$currentSection] = @{}
        }
        $iniData[$currentSection][$key] = $value
    }
}

Write-Pass "app.ini cargado. Secciones encontradas: $($iniData.Keys -join ', ')."

# Función helper para leer valores del INI parseado.
function Get-IniValue {
    param([string]$Section, [string]$Key)
    $s = $Section.ToLower()
    $k = $Key.ToLower()
    if ($iniData.ContainsKey($s) -and $iniData[$s].ContainsKey($k)) {
        return $iniData[$s][$k]
    }
    return $null
}

# ===================================================
# 1. SECCIONES REQUERIDAS
# ===================================================
Write-Section "1. Secciones requeridas"

$requiredSections = @("database", "repository", "server", "security", "session", "log")
foreach ($section in $requiredSections) {
    if ($iniData.ContainsKey($section)) {
        Write-Pass "Sección [$section] presente."
    }
    else {
        Write-Fail "Sección [$section] no encontrada en app.ini."
    }
}

# ===================================================
# 2. SEGURIDAD: INSTALL_LOCK Y SECRET_KEY
# ===================================================
Write-Section "2. Seguridad básica"

$installLock = Get-IniValue "security" "install_lock"
if ($installLock -eq "true") {
    Write-Pass "INSTALL_LOCK = true. La instalación web está bloqueada correctamente."
}
else {
    Write-Fail "INSTALL_LOCK no está en 'true'. El wizard de instalación está accesible públicamente."
}

$secretKey = Get-IniValue "security" "secret_key"
if ([string]::IsNullOrWhiteSpace($secretKey)) {
    Write-Fail "SECRET_KEY está vacío. El servidor Gogs no puede funcionar de forma segura sin él."
}
elseif ($secretKey -eq "!#@FDEWREWR&*") {
    Write-Fail "SECRET_KEY tiene el valor por defecto de los ejemplos. Cámbialo inmediatamente en producción."
}
else {
    Write-Pass "SECRET_KEY está definido ($($secretKey.Length) caracteres)."
}

# ===================================================
# 3. BASE DE DATOS
# ===================================================
Write-Section "3. Configuración de base de datos"

$dbType = Get-IniValue "database" "type"
if ([string]::IsNullOrWhiteSpace($dbType)) {
    Write-Fail "La clave TYPE de [database] no está definida."
}
elseif ($dbType -eq "sqlite3") {
    Write-Pass "Tipo de base de datos: sqlite3 (modo local de desarrollo)."
    
    # Verificamos que el archivo .db existe en el volumen de datos
    $dbPath = Get-IniValue "database" "path"
    # El path en el ini es dentro del contenedor (/data/...), mapeamos al path local
    $localDbPath = Join-Path $PSScriptRoot "..\..\gogs-data\gogs\gogs.db"
    if (Test-Path $localDbPath) {
        $dbSize = (Get-Item $localDbPath).Length
        Write-Pass "Archivo gogs.db encontrado ($dbSize bytes)."
    }
    else {
        Write-Warn "No se encontró gogs-data/gogs/gogs.db. ¿El contenedor ha iniciado alguna vez?"
    }
}
else {
    Write-Warn "Tipo de base de datos configurado: '$dbType'. Para desarrollo local se espera 'sqlite3'."
}

# ===================================================
# 4. SERVIDOR HTTP
# ===================================================
Write-Section "4. Configuración del servidor HTTP"

$httpPort = Get-IniValue "server" "http_port"
if ($httpPort -eq "3000") {
    Write-Pass "HTTP_PORT = 3000 (coincide con el mapeo de Docker)."
}
elseif (-not [string]::IsNullOrWhiteSpace($httpPort)) {
    Write-Warn "HTTP_PORT = $httpPort. Asegúrate de que coincide con el mapeo de puertos en docker-compose.yml."
}
else {
    Write-Warn "HTTP_PORT no definida. Se usará el valor por defecto de Gogs (3000)."
}

$externalUrl = Get-IniValue "server" "external_url"
if ([string]::IsNullOrWhiteSpace($externalUrl)) {
    Write-Warn "EXTERNAL_URL no está definida. Los enlaces de clonación pueden generarse incorrectamente."
}
elseif ($externalUrl -match "localhost") {
    Write-Pass "EXTERNAL_URL apunta a localhost (entorno de desarrollo: $externalUrl)."
}
else {
    Write-Pass "EXTERNAL_URL configurada para producción: $externalUrl"
}

# ===================================================
# 5. ADVERTENCIAS PARA PRODUCCIÓN
# ===================================================
Write-Section "5. Verificaciones de producción"

$emailEnabled = Get-IniValue "email" "enabled"
if ($emailEnabled -eq "true") {
    Write-Pass "Email habilitado."
    $emailHost = Get-IniValue "email" "host"
    if ([string]::IsNullOrWhiteSpace($emailHost)) {
        Write-Fail "Email habilitado pero HOST de email no configurado."
    }
}
else {
    Write-Warn "Email deshabilitado (EMAIL.ENABLED = false). Los usuarios no recibirán notificaciones."
}

$disableReg = Get-IniValue "auth" "disable_registration"
if ($disableReg -ne "true") {
    Write-Warn "El registro público está HABILITADO. Considera desactivarlo en producción: [auth] DISABLE_REGISTRATION = true"
}
else {
    Write-Pass "Registro público deshabilitado. Solo el administrador puede crear cuentas."
}

# ===================================================
# RESUMEN
# ===================================================
Write-Host ""
Write-Host "================================================" -ForegroundColor DarkCyan
Write-Host " PASADOS: $($script:Passed)  FALLADOS: $($script:Failed)  AVISOS: $($script:Warned)" -ForegroundColor White
Write-Host "================================================" -ForegroundColor DarkCyan

if ($script:Failed -gt 0) {
    Write-Host " app.ini: PROBLEMAS ENCONTRADOS — revisa los fallos." -ForegroundColor Red
    exit 1
}
else {
    Write-Host " app.ini: OK (revisa los avisos si son relevantes para tu entorno)." -ForegroundColor Green
    exit 0
}
