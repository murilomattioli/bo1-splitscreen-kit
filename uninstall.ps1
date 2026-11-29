<#
.SYNOPSIS
  Remove o que o install.ps1 criou: pasta de instalação, atalhos e os dois jogos no Steam.
  A pasta do Black Ops nunca é tocada (main e zone são só links e são desfeitos antes de apagar).
#>
param(
    [string] $InstallDir = (Join-Path $env:LOCALAPPDATA 'OpenBLOPS-BO1'),
    [switch] $Yes,
    [switch] $RemoveSaves,
    [switch] $NoSteam
)

. (Join-Path $PSScriptRoot 'tools\common.ps1')
Assert-NoSmartAppControl
Import-Kit

$steamRoot = Get-SteamRoot
if ($steamRoot -and -not $NoSteam) {
    Write-Step 'Removendo do Steam'
    $accounts = @(Get-SteamAccounts $steamRoot)
    $names = @($Script:ShortcutNames.Values)
    $touch = @($accounts | Where-Object {
        $v = Join-Path $steamRoot "userdata\$_\config\shortcuts.vdf"
        (Test-Path -LiteralPath $v) -and (@(([Bo1Kit.Steam]::Load($v)).Children | Where-Object { $_.Get('AppName') -and $names -contains $_.Get('AppName').Text }).Count -gt 0)
    })
    $wasRunning = $false
    if ($touch.Count) { $wasRunning = Stop-SteamClient $steamRoot -Yes:$Yes }
    foreach ($acc in $touch) {
        $cfg = Join-Path $steamRoot "userdata\$acc\config"
        $vdfPath = Join-Path $cfg 'shortcuts.vdf'
        $root = [Bo1Kit.Steam]::Load($vdfPath)
        foreach ($e in @($root.Children)) {
            $n = $e.Get('AppName')
            if ($n -and $names -contains $n.Text) { Remove-GridFiles (Join-Path $cfg 'grid') $e.Get('appid').Int }
        }
        $removed = [Bo1Kit.Steam]::Remove($root, $names)
        [Bo1Kit.Steam]::Save($root, $vdfPath)
        Write-Ok "Biblioteca do Steam: $removed atalho(s) removido(s)"
    }
    if ($wasRunning) { Start-SteamClient $steamRoot }
}

Write-Step 'Removendo atalhos'
$desktop = [Environment]::GetFolderPath('Desktop')
foreach ($n in 'Black Ops Zumbis', 'Black Ops Multiplayer') {
    foreach ($ext in '.url', '.lnk') {
        $p = Join-Path $desktop "$n$ext"
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
    }
}
$startDir = Join-Path ([Environment]::GetFolderPath('Programs')) 'Black Ops (OpenBLOPS)'
if (Test-Path -LiteralPath $startDir) { Remove-Item -LiteralPath $startDir -Recurse -Force }

if (Test-Path -LiteralPath $InstallDir) {
    Write-Step "Removendo $(Format-DisplayPath $InstallDir)"
    foreach ($name in 'main', 'zone') {
        $link = Join-Path $InstallDir $name
        if ((Test-Path -LiteralPath $link) -and -not (Remove-Junction $link)) {
            throw "$link não é um link; não apago para não perder arquivos. Remova à mão."
        }
    }
    # players\ guarda configurações e progresso do OpenBLOPS: fica, a menos que -RemoveSaves
    # o Explorer pode segurar o ícone por alguns segundos depois que os atalhos somem: tenta de novo
    foreach ($item in Get-ChildItem -LiteralPath $InstallDir -Force | Where-Object { $RemoveSaves -or $_.Name -ne 'players' }) {
        for ($try = 1; ; $try++) {
            try { Remove-Item -LiteralPath $item.FullName -Recurse -Force -ErrorAction Stop; break }
            catch { if ($try -ge 10) { throw }; Start-Sleep -Seconds 1 }
        }
    }
    if ($RemoveSaves -or -not (Get-ChildItem -LiteralPath $InstallDir -Force)) { Remove-Item -LiteralPath $InstallDir -Recurse -Force }
    else { Write-Info "Configurações e progresso mantidos em $(Format-DisplayPath $InstallDir)\players (use -RemoveSaves para apagar)" }
}
Write-Host "`nRemovido. A pasta do Black Ops não foi tocada." -ForegroundColor Green
