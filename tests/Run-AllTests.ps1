<#
.SYNOPSIS
    Ejecuta toda la suite de tests de ANJPT-OS Gogs en el orden correcto.

.DESCRIPTION
    Orquestador principal que lanza en secuencia:
    1. Tests de validación del CSS (sin infraestructura).
    2. Tests de validación del app.ini (sin infraestructura).
    3. Tests de humo del Docker (requiere contenedor arriba).

    Soporta ejecución parcial mediante el parámetro -Suite.

.EXAMPLE
    .\tests\Run-AllTests.ps1
    .\tests\Run-AllTests.ps1 -Suite css
    .\tests\Run-AllTests.ps1 -Suite smoke
    .\tests\Run-AllTests.ps1 -Suite config

.NOTES
    Código de salida: 0 = todo OK, 1 = algún fallo en cualquier suite.
#>

param(
    # Puede ser 'all', 'css', 'config' o 'smoke'.
    [ValidateSet("all", "css", "config", "smoke")]
    [string]$Suite = "all"
)

$overallFailed = 0

function Invoke-Suite {
    param(
        [string]$Name,
        [string]$ScriptPath
    )
    Write-Host ""
    Write-Host "##############################################" -ForegroundColor DarkMagenta
    Write-Host "#  Suite: $Name" -ForegroundColor Magenta
    Write-Host "##############################################" -ForegroundColor DarkMagenta

    & $ScriptPath
    if ($LASTEXITCODE -ne 0) {
        $script:overallFailed++
        Write-Host "  => Suite '$Name' FALLADA." -ForegroundColor Red
    } else {
        Write-Host "  => Suite '$Name' OK." -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  ANJPT-OS Gogs — Test Runner               ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════╝" -ForegroundColor Cyan

if ($Suite -eq "all" -or $Suite -eq "css") {
    Invoke-Suite "CSS Cyberpunk" (Join-Path $PSScriptRoot "css\Test-CyberpunkCSS.ps1")
}

if ($Suite -eq "all" -or $Suite -eq "config") {
    Invoke-Suite "Config app.ini" (Join-Path $PSScriptRoot "config\Test-AppIni.ps1")
}

if ($Suite -eq "all" -or $Suite -eq "smoke") {
    Invoke-Suite "Smoke Docker" (Join-Path $PSScriptRoot "smoke\Test-Docker.ps1")
}

Write-Host ""
if ($overallFailed -gt 0) {
    Write-Host "  RESULTADO GLOBAL: $overallFailed suite(s) fallada(s)." -ForegroundColor Red
    exit 1
} else {
    Write-Host "  RESULTADO GLOBAL: TODAS LAS SUITES OK." -ForegroundColor Green
    exit 0
}
