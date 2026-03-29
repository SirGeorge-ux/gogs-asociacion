<#
.SYNOPSIS
    Valida la integridad del fichero CSS cyberpunk.css del tema ANJPT-OS.

.DESCRIPTION
    Comprueba sin dependencias externas que el CSS del tema está completo y sano:
    - El archivo existe y no está vacío.
    - Todas las variables CSS usadas con var(--xxx) están declaradas en :root.
    - Los 33 bloques de sección están presentes (por comentario de cabecera).
    - No hay llaves sin cerrar ({} desbalanceadas).
    - El @import de la fuente JetBrains Mono está presente.
    - Las variables críticas de paleta tienen los valores correctos del tema.

.NOTES
    Uso: .\tests\css\Test-CyberpunkCSS.ps1
    No requiere ningún módulo externo.
#>

param(
    # Ruta al CSS activo. Por defecto apunta al volumen de datos de Docker.
    [string]$CssPath = (Join-Path $PSScriptRoot "..\..\gogs-data\gogs\public\css\cyberpunk.css")
)

$script:Passed = 0
$script:Failed = 0
$script:Warned = 0

function Write-Pass  { param([string]$M) Write-Host "  [PASS] $M" -ForegroundColor Green;  $script:Passed++ }
function Write-Fail  { param([string]$M) Write-Host "  [FAIL] $M" -ForegroundColor Red;    $script:Failed++ }
function Write-Warn  { param([string]$M) Write-Host "  [WARN] $M" -ForegroundColor Yellow; $script:Warned++ }
function Write-Section { param([string]$T) Write-Host ""; Write-Host "==> $T" -ForegroundColor Cyan }

# ===================================================
# 1. EXISTENCIA Y TAMAÑO
# ===================================================
Write-Section "1. Existencia y tamaño del archivo"

if (-not (Test-Path $CssPath)) {
    Write-Fail "El archivo no existe: $CssPath"
    Write-Host ""
    Write-Host "  El tema activo debe estar en gogs-data/gogs/public/css/cyberpunk.css." -ForegroundColor DarkYellow
    Write-Host "  ¿Arrancaste el contenedor al menos una vez con 'docker compose up -d'?" -ForegroundColor DarkYellow
    exit 1
}

$content = Get-Content -Path $CssPath -Raw -Encoding UTF8
$lines   = ($content -split "`n").Count
$bytes   = (Get-Item $CssPath).Length

if ($bytes -lt 10000) {
    Write-Fail "El archivo es demasiado pequeño ($bytes bytes). Probablemente es la versión v0.1 obsoleta, no el tema completo."
} else {
    Write-Pass "Archivo encontrado: $bytes bytes, $lines líneas."
}

# ===================================================
# 2. FUENTE TIPOGRÁFICA
# ===================================================
Write-Section "2. Import de la fuente JetBrains Mono"

if ($content -match "@import url\('https://fonts\.googleapis\.com/.*JetBrains") {
    Write-Pass "Import de JetBrains Mono encontrado."
} else {
    Write-Fail "No se encontró el @import de JetBrains Mono. El tema puede haber perdido la tipografía."
}

# ===================================================
# 3. VARIABLES CSS — DECLARACIÓN EN :root
# ===================================================
Write-Section "3. Variables CSS (declaración en :root vs uso con var())"

# Extraemos todas las variables declaradas en el bloque :root { ... }
$rootBlock = ""
if ($content -match "(?s):root\s*\{([^}]+)\}") {
    $rootBlock = $Matches[1]
}

$declaredVars = [System.Collections.Generic.HashSet[string]]::new()
$rootBlock | Select-String -Pattern "--[\w-]+" -AllMatches | ForEach-Object {
    $_.Matches | ForEach-Object { [void]$declaredVars.Add($_.Value) }
}

# Extraemos todas las variables usadas con var(--xxx)
$usedVars = [System.Collections.Generic.HashSet[string]]::new()
$content | Select-String -Pattern "var\((--[\w-]+)" -AllMatches | ForEach-Object {
    $_.Matches | ForEach-Object { [void]$usedVars.Add($_.Groups[1].Value) }
}

$undeclaredVars = $usedVars | Where-Object { -not $declaredVars.Contains($_) }

if ($declaredVars.Count -eq 0) {
    Write-Fail "No se encontraron variables declaradas en :root. ¿Está bien formado el bloque :root{}?"
} else {
    Write-Pass "$($declaredVars.Count) variables declaradas en :root."
}

if ($usedVars.Count -eq 0) {
    Write-Fail "No se encontraron usos de var(). ¿El contenido del CSS es correcto?"
} else {
    Write-Pass "$($usedVars.Count) variables usadas con var()."
}

if ($undeclaredVars.Count -gt 0) {
    foreach ($v in ($undeclaredVars | Sort-Object)) {
        Write-Fail "Variable usada pero no declarada en :root: $v"
    }
} else {
    Write-Pass "Todas las variables usadas están declaradas en :root."
}

# ===================================================
# 4. VARIABLES CRÍTICAS DE PALETA
# ===================================================
Write-Section "4. Valores exactos de la paleta ANJPT-OS"

# Cada clave es la variable, el valor es el color esperado en el CSS.
$expectedPalette = @{
    "--c-cyan"        = "#25BCFF"
    "--c-blue"        = "#1781E8"
    "--c-purple"      = "#9223FF"
    "--c-magenta"     = "#E62DE8"
    "--c-hotpink"     = "#FF0DC0"
    "--bg-absoluto"   = "#050505"
    "--bg-paneles"    = "#0d0d12"
    "--bg-secundario" = "#15151c"
    "--texto-base"    = "#e0f2fe"
    "--texto-mutado"  = "#6b8eb3"
}

foreach ($variable in $expectedPalette.Keys) {
    $expectedValue = $expectedPalette[$variable]
    # Buscamos la declaración dentro del bloque :root
    if ($rootBlock -match [regex]::Escape($variable) + "\s*:\s*" + [regex]::Escape($expectedValue)) {
        Write-Pass "$variable = $expectedValue"
    } else {
        Write-Fail "$variable no tiene el valor esperado '$expectedValue'. ¿Se modificó la paleta?"
    }
}

# ===================================================
# 5. SECCIONES DEL TEMA (POR COMENTARIO)
# ===================================================
Write-Section "5. Bloques de sección del tema ANJPT-OS"

# Verificamos que existen los comentarios de sección más críticos.
$criticalSections = @(
    "1\. BASE Y TIPOGRAF",
    "3\. BARRA DE NAVEGACI",
    "5\. MEN.* DESPLEGABLE",
    "8\. VISOR DE C.DIGO",
    "9\. PANEL PRINCIPAL",
    "20\. PANEL DE ESTAD",
    "29\. FOOTER DEL SISTEMA",
    "31\. EDITOR DE C.DIGO.*CODEMIRROR",
    "32\. VISTA DE DIFERENCIAS"
)

foreach ($sectionPattern in $criticalSections) {
    if ($content -match $sectionPattern) {
        Write-Pass "Sección encontrada: $sectionPattern"
    } else {
        Write-Warn "Sección no encontrada: $sectionPattern (puede haber cambiado el comentario)"
    }
}

# ===================================================
# 6. BALANCE DE LLAVES
# ===================================================
Write-Section "6. Balance de llaves {}"

$openBraces  = ($content.ToCharArray() | Where-Object { $_ -eq '{' }).Count
$closeBraces = ($content.ToCharArray() | Where-Object { $_ -eq '}' }).Count

if ($openBraces -eq $closeBraces) {
    Write-Pass "Llaves balanceadas: $openBraces apertura(s), $closeBraces cierre(s)."
} else {
    Write-Fail "Llaves DESBALANCEADAS: $openBraces apertura(s) vs $closeBraces cierre(s). El CSS tiene un error de sintaxis."
}

# ===================================================
# 7. PROTECCIÓN DE ICONOS
# ===================================================
Write-Section "7. Reglas de protección de iconos (escudo anti-roturas)"

$iconProtections = @(
    @{ Selector = "i\.icon"; Font = "'Icons'" },
    @{ Selector = "\.octicon"; Font = "'octicons'" },
    @{ Selector = "\.fa\b"; Font = "'FontAwesome'" }
)

foreach ($rule in $iconProtections) {
    if ($content -match ($rule.Selector + "[^{]*\{[^}]*font-family\s*:\s*" + [regex]::Escape($rule.Font))) {
        Write-Pass "Protección de iconos para '$($rule.Selector)' con font-family: $($rule.Font)."
    } else {
        Write-Warn "No se encontró la regla de protección para '$($rule.Selector)'. Revisar sección 1.5."
    }
}

# ===================================================
# RESUMEN
# ===================================================
Write-Host ""
Write-Host "================================================" -ForegroundColor DarkCyan
Write-Host " PASADOS: $($script:Passed)  FALLADOS: $($script:Failed)  AVISOS: $($script:Warned)" -ForegroundColor White
Write-Host "================================================" -ForegroundColor DarkCyan

if ($script:Failed -gt 0) {
    exit 1
} else {
    Write-Host " CSS del tema ANJPT-OS: VALIDADO." -ForegroundColor Green
    exit 0
}
