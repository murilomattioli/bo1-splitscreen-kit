# Funções comuns ao instalador e ao desinstalador.
$ErrorActionPreference = 'Stop'

$Script:Bo1AppId = 42700
$Script:ShortcutNames = @{
    sp = 'Black Ops Zumbis (OpenBLOPS)'
    mp = 'Black Ops Multiplayer (OpenBLOPS)'
}

function Write-Step([string] $text) { Write-Host "`n==> $text" -ForegroundColor Cyan }
function Write-Ok([string] $text) { Write-Host "    $text" -ForegroundColor Green }
function Write-Info([string] $text) { Write-Host "    $text" }
function Write-Warn2([string] $text) { Write-Host "    AVISO: $text" -ForegroundColor Yellow }

function Assert-NoSmartAppControl {
    # O Controle Inteligente de Aplicativos do Windows 11 bloqueia programas sem assinatura digital (o jogo) e deixa o
    # PowerShell em modo restrito (o instalador). Não há exceção por programa: só desligando. Este código evita
    # chamadas .NET porque também precisa rodar no modo restrito.
    $policy = Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -ErrorAction SilentlyContinue
    $state = if ($policy) { $policy.VerifiedAndReputablePolicyState } else { $null }   # 0 desligado, 1 ligado, 2 avaliação
    $restricted = $ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage'
    if ($state -ne 1 -and -not $restricted) { return }

    Write-Host ''
    Write-Host '==> O Controle Inteligente de Aplicativos do Windows está ligado' -ForegroundColor Yellow
    Write-Host '    Ele bloqueia programas sem assinatura digital, como este instalador e o jogo.'
    Write-Host '    O Windows não permite exceção para um programa só; para jogar, ele precisa ficar desligado.'
    Write-Host '    O antivírus do Windows (Defender) continua ligado.'
    Write-Host ''
    Write-Host '    1. Na tela que vai abrir, escolha "Desativado" e confirme se o Windows perguntar.'
    Write-Host '    2. Rode o install de novo.'
    Write-Host ''
    Read-Host '    Aperte Enter para abrir a tela do Controle Inteligente de Aplicativos' | Out-Null
    Start-Process 'windowsdefender://smartapp'
    exit 1
}

function Format-DisplayPath([string] $path) {
    # Mostra caminhos sem o nome de usuário (ex.: %LOCALAPPDATA%\OpenBLOPS-BO1).
    foreach ($v in 'LOCALAPPDATA', 'APPDATA', 'USERPROFILE') {
        $root = [Environment]::GetEnvironmentVariable($v)
        if ($root -and $path.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { return "%$v%" + $path.Substring($root.Length) }
    }
    return $path
}

function Import-Kit {
    if (-not ('Bo1Kit.Steam' -as [type])) {
        $src = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'Kit.cs')
        Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing
    }
}

function Get-SteamRoot {
    $key = Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue
    if ($key -and $key.SteamPath -and (Test-Path -LiteralPath $key.SteamPath)) {
        return (Resolve-Path -LiteralPath $key.SteamPath).Path
    }
    foreach ($p in "${env:ProgramFiles(x86)}\Steam", "$env:ProgramFiles\Steam") {
        if (Test-Path -LiteralPath (Join-Path $p 'steam.exe')) { return $p }
    }
    return $null
}

function Get-SteamLibraries([string] $steamRoot) {
    $libs = New-Object System.Collections.Generic.List[string]
    if ($steamRoot) { $libs.Add($steamRoot) }
    $vdf = Join-Path $steamRoot 'steamapps\libraryfolders.vdf'
    if ($steamRoot -and (Test-Path -LiteralPath $vdf)) {
        foreach ($m in [regex]::Matches((Get-Content -Raw -LiteralPath $vdf), '"path"\s+"([^"]+)"')) {
            $p = $m.Groups[1].Value -replace '\\\\', '\'
            if (-not $libs.Contains($p)) { $libs.Add($p) }
        }
    }
    return $libs
}

function Test-GameDir([string] $dir) {
    # [IO.Path]::Combine em vez de Join-Path: Join-Path dá erro quando o disco do caminho não existe
    if (-not $dir) { return $false }
    try {
        return (Test-Path -LiteralPath ([IO.Path]::Combine($dir, 'BlackOps.exe'))) -and
            (Test-Path -LiteralPath ([IO.Path]::Combine($dir, 'main'))) -and
            (Test-Path -LiteralPath ([IO.Path]::Combine($dir, 'zone')))
    } catch { return $false }
}

function Find-GameDir([string] $steamRoot) {
    # 1) bibliotecas que o Steam deste PC conhece; 2) pastas comuns em todos os discos
    $candidates = New-Object System.Collections.Generic.List[string]
    if ($steamRoot) { foreach ($l in (Get-SteamLibraries $steamRoot)) { $candidates.Add($l) } }
    foreach ($drive in [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady }) {
        foreach ($sub in 'SteamLibrary', 'Steam', 'Games\Steam', 'Jogos\Steam', 'Program Files (x86)\Steam', 'Program Files\Steam') {
            $candidates.Add((Join-Path $drive.RootDirectory.FullName $sub))
        }
    }
    foreach ($lib in $candidates) {
        # bibliotecas antigas do Steam podem apontar para um disco que não existe mais neste PC: pula
        if (-not (Test-Path -LiteralPath $lib)) { continue }
        $acf = [IO.Path]::Combine($lib, "steamapps\appmanifest_$Script:Bo1AppId.acf")
        $name = 'Call of Duty Black Ops'
        if (Test-Path -LiteralPath $acf) {
            $m = [regex]::Match((Get-Content -Raw -LiteralPath $acf), '"installdir"\s+"([^"]+)"')
            if ($m.Success) { $name = $m.Groups[1].Value }
        }
        $dir = [IO.Path]::Combine($lib, "steamapps\common\$name")
        if (Test-GameDir $dir) { return $dir }
    }
    return $null
}

function Select-GameDir {
    # Janela para a pessoa escolher a pasta do jogo. Aceita a própria pasta ou uma pasta acima dela
    # (ex.: ...\steamapps\common). Devolve $null se cancelar.
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = 'Escolha a pasta "Call of Duty Black Ops" (a que tem BlackOps.exe)'
    $dialog.ShowNewFolderButton = $false
    for (;;) {
        if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
        $picked = $dialog.SelectedPath
        foreach ($dir in $picked, (Join-Path $picked 'Call of Duty Black Ops'), (Join-Path $picked 'steamapps\common\Call of Duty Black Ops')) {
            if (Test-GameDir $dir) { return $dir }
        }
        [System.Windows.Forms.MessageBox]::Show("Essa pasta não tem o Black Ops (BlackOps.exe, main e zone):`n$picked", 'Black Ops Split-Screen Kit') | Out-Null
    }
}

function Get-SteamAccounts([string] $steamRoot) {
    # Contas deste PC que têm o Black Ops; se nenhuma tiver, a última conta usada.
    $userdata = Join-Path $steamRoot 'userdata'
    if (-not (Test-Path -LiteralPath $userdata)) { return @() }
    $withGame = @()
    foreach ($d in Get-ChildItem -LiteralPath $userdata -Directory | Where-Object { $_.Name -match '^\d+$' -and $_.Name -ne '0' }) {
        $cfg = Join-Path $d.FullName 'config\localconfig.vdf'
        if ((Test-Path -LiteralPath $cfg) -and (Select-String -LiteralPath $cfg -Pattern "`"$Script:Bo1AppId`"" -SimpleMatch -Quiet)) {
            $withGame += $d.Name
        }
    }
    if ($withGame.Count) { return $withGame }
    $login = Join-Path $steamRoot 'config\loginusers.vdf'
    if (Test-Path -LiteralPath $login) {
        $text = Get-Content -Raw -LiteralPath $login
        foreach ($m in [regex]::Matches($text, '"(\d{17})"\s*\{([^}]*)\}')) {
            if ($m.Groups[2].Value -match '"MostRecent"\s+"1"') {
                return @([string]([uint64]$m.Groups[1].Value - 76561197960265728))
            }
        }
    }
    return @()
}

function Test-SteamRunning { return [bool](Get-Process -Name steam -ErrorAction SilentlyContinue) }

function Stop-SteamClient([string] $steamRoot, [switch] $Yes) {
    if (-not (Test-SteamRunning)) { return $false }
    if (-not $Yes) {
        $a = Read-Host '    O Steam precisa fechar por alguns segundos para salvar os atalhos. Fechar agora? (S/n)'
        if ($a -and $a -notmatch '^[sSyY]') { throw 'Cancelado: feche o Steam e rode de novo, ou use -NoSteam.' }
    }
    Start-Process -FilePath (Join-Path $steamRoot 'steam.exe') -ArgumentList '-shutdown'
    for ($i = 0; $i -lt 60 -and (Test-SteamRunning); $i++) { Start-Sleep -Seconds 1 }
    if (Test-SteamRunning) { throw 'O Steam não fechou. Feche pelo menu Steam > Sair e rode de novo.' }
    return $true
}

function Start-SteamClient([string] $steamRoot) {
    # Abre o Steam como processo independente (via WMI). Se ele for filho deste console, ao iniciar do zero
    # ele derruba a janela do instalador, e a pessoa não vê o fim nem os erros.
    $exe = Join-Path $steamRoot 'steam.exe'
    $r = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$exe`""; CurrentDirectory = $steamRoot }
    if ($r.ReturnValue -ne 0) { Write-Warn2 "não consegui reabrir o Steam (código $($r.ReturnValue)); abra pelo menu Iniciar" }
}

function Remove-Junction([string] $path) {
    # Apaga só o link, nunca o conteúdo da pasta do jogo.
    $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        [IO.Directory]::Delete($path, $false)
        return $true
    }
    return $false
}

function Remove-GridFiles([string] $grid, [uint32] $appid) {
    foreach ($suffix in 'p.jpg', '.jpg', '_hero.jpg', '_logo.png', '_icon.ico', '_icon.png', '.json') {
        $f = Join-Path $grid "$appid$suffix"
        if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force }
    }
}
