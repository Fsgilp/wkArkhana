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
$godotVersion = (& $GodotExe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $godotVersion -notmatch '^4\.7\.stable') {
    throw "Se esperaba Godot 4.7 estable; versión obtenida: $godotVersion"
}

$projectPath = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$presetPath = Join-Path $projectPath 'export_presets.cfg'
if (-not (Test-Path -LiteralPath $presetPath -PathType Leaf)) {
    throw "Falta export_presets.cfg. Crea y valida el preset 'Windows Desktop' en Godot antes de exportar."
}

$buildPath = Join-Path $projectPath 'build\windows'
New-Item -ItemType Directory -Force -Path $buildPath | Out-Null
$outputPath = Join-Path $buildPath 'ArkhanaAcademia.exe'
$logPath = Join-Path $env:TEMP ('arkhana-godot-export-' + [guid]::NewGuid().ToString('N') + '.log')

try {
    $previousErrorActionPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & $GodotExe --headless --path $projectPath --export-release 'Windows Desktop' $outputPath *> $logPath
        $exportExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }

    Get-Content -LiteralPath $logPath
    if ($exportExitCode -ne 0) {
        throw "Falló la exportación Windows (código $exportExitCode)."
    }
    if (-not (Test-Path -LiteralPath $outputPath -PathType Leaf)) {
        throw "Godot terminó sin error pero no se creó el ejecutable esperado: $outputPath"
    }
}
finally {
    if (Test-Path -LiteralPath $logPath) {
        Remove-Item -LiteralPath $logPath
    }
}

Write-Output "Exportación creada: $outputPath"
