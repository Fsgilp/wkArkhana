param(
    [string]$GodotExe = $env:GODOT_EXE
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($GodotExe)) {
    $GodotExe = Join-Path $PSScriptRoot '.local\godot-4.7\Godot_v4.7-stable_win64_console.exe'
}
if (-not (Test-Path -LiteralPath $GodotExe -PathType Leaf)) {
    throw "No existe el ejecutable Godot indicado: $GodotExe"
}

$projectPath = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$godotVersion = (& $GodotExe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $godotVersion -notmatch '^4\.7\.stable') {
    throw "Se esperaba Godot 4.7 estable; versión obtenida: $godotVersion"
}

$logPath = Join-Path $env:TEMP ('arkhana-godot-import-' + [guid]::NewGuid().ToString('N') + '.log')
try {
    $previousErrorActionPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & $GodotExe --headless --path $projectPath --editor --import *> $logPath
        $importExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }

    $importOutput = Get-Content -LiteralPath $logPath -Raw
    Write-Output $importOutput

    if ($importExitCode -ne 0) {
        throw "Falló la importación headless de Godot (código $importExitCode)."
    }
    if ($importOutput -match 'SCRIPT ERROR:|ERROR: Failed to load script') {
        throw "Godot informó errores de script durante la importación. Revisa la salida anterior."
    }
}
finally {
    if (Test-Path -LiteralPath $logPath) {
        Remove-Item -LiteralPath $logPath
    }
}
