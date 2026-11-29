<#
.SYNOPSIS
  Instala o OpenBLOPS (Black Ops 1 nativo, com split-screen) usando os arquivos do seu Black Ops de PC.

.DESCRIPTION
  1. Acha o Black Ops em qualquer disco (bibliotecas do Steam deste PC). Se não achar, abre uma janela para escolher
     a pasta do jogo. Também dá para indicar com -GameDir.
  2. Copia os executáveis do kit para -InstallDir e liga as pastas main/zone do jogo (sem copiar nem alterar o jogo).
  3. Usa a resolução e os Hz atuais do monitor principal (tela cheia, FPS = Hz).
  4. Gera ícone e logo com selo de split-screen a partir dos arquivos do próprio jogo.
  5. Cria atalhos no Menu Iniciar (abrem direto) e na Área de Trabalho (abrem pelo Steam).
  6. Adiciona os dois jogos ao Steam com capa, ícone e logo, para o Steam Input (controles) funcionar.

.EXAMPLE
  .\install.ps1
  .\install.ps1 -GameDir "<pasta do jogo>\Call of Duty Black Ops" -NoSteam
#>
param(
    [string] $GameDir,
    [string] $InstallDir = (Join-Path $env:LOCALAPPDATA 'OpenBLOPS-BO1'),
    [switch] $NoSteam,          # não mexe no Steam
    [switch] $Yes,              # não pergunta antes de fechar o Steam
    [string] $Resolution,       # ex.: 1920x1080 (padrão: a do monitor principal)
    [int]    $Refresh,          # ex.: 165 (padrão: o do monitor principal)
    [string] $TestSteamUserdata, # só para testes: pasta userdata alternativa; não fecha o Steam
    [switch] $Update            # usado pelo iniciador: só troca os arquivos do kit (sem Steam e sem atalhos)
)

. (Join-Path $PSScriptRoot 'tools\common.ps1')
Assert-NoSmartAppControl

$kitFiles = @('bin\OpenBLOPS.exe', 'bin\OpenBLOPS-MP.exe', 'bin\steam_api.dll', 'bin\LICENSE-OpenBLOPS-GPL3.txt', 'VERSION.txt')
if ($Update) {
    # Atualização feita pelo iniciador (launch.ps1): troca executáveis, VERSION e o próprio iniciador. O jogo, o Steam,
    # os atalhos e as configurações ficam como estão. Falha (por exemplo, jogo aberto) devolve código 1.
    if (-not (Test-Path -LiteralPath (Join-Path $InstallDir 'launch-args.txt'))) { Write-Warn2 'instalação antiga sem iniciador; rode o install completo'; exit 1 }
    foreach ($f in $kitFiles) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot $f) -Destination $InstallDir -Force }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'tools\launch.ps1') -Destination (Join-Path $InstallDir 'launch.ps1') -Force
    Get-ChildItem -LiteralPath $InstallDir -File | Unblock-File
    Write-Ok ("atualizado: " + (Get-Content -LiteralPath (Join-Path $InstallDir 'VERSION.txt') | Select-Object -First 1))
    exit 0
}

Import-Kit
Add-Type -AssemblyName System.Windows.Forms

$kit = $PSScriptRoot
$version = Get-Content -Raw -LiteralPath (Join-Path $kit 'VERSION.txt')

Write-Host "Black Ops 1 Split-Screen Kit" -ForegroundColor White
Write-Host (($version.Trim() -split "`n")[0..1] -join ' · ')

# --- 1. Jogo -------------------------------------------------------------------------------
Write-Step 'Procurando o Black Ops'
$steamRoot = Get-SteamRoot
if ($GameDir) {
    if (-not (Test-GameDir $GameDir)) { throw "A pasta indicada em -GameDir não tem o Black Ops (BlackOps.exe, main e zone): $GameDir" }
} else {
    $GameDir = Find-GameDir $steamRoot
    if (-not $GameDir) {
        Write-Info 'Não achei o jogo automaticamente. Escolha a pasta "Call of Duty Black Ops" na janela que abriu.'
        $GameDir = Select-GameDir
        if (-not $GameDir) { throw 'Instalação cancelada: nenhuma pasta do Black Ops foi escolhida.' }
    }
}
$GameDir = (Resolve-Path -LiteralPath $GameDir).Path
$zones = @(Get-ChildItem -LiteralPath (Join-Path $GameDir 'zone') -Recurse -Filter 'zombie_*.ff' | Where-Object { $_.Name -notmatch '_patch' })
Write-Ok "Jogo: $(Format-DisplayPath $GameDir)"
Write-Info "Mapas de zumbis encontrados: $($zones.Count)"

# --- 2. Arquivos ---------------------------------------------------------------------------
Write-Step "Instalando em $(Format-DisplayPath $InstallDir)"
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
foreach ($f in $kitFiles) { Copy-Item -LiteralPath (Join-Path $kit $f) -Destination $InstallDir -Force }
Copy-Item -LiteralPath (Join-Path $kit 'tools\launch.ps1') -Destination (Join-Path $InstallDir 'launch.ps1') -Force
foreach ($f in 'binkw32.dll', 'localization.txt') {
    $src = Join-Path $GameDir $f
    if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $InstallDir -Force }
    else { Write-Warn2 "$f não está na pasta do jogo" }
}
foreach ($name in 'main', 'zone') {
    $link = Join-Path $InstallDir $name
    $target = Join-Path $GameDir $name
    if (Test-Path -LiteralPath $link) {
        if (-not (Remove-Junction $link)) { throw "$link existe e não é um link. Mova essa pasta e rode de novo." }
    }
    New-Item -ItemType Junction -Path $link -Target $target | Out-Null
}
Get-ChildItem -LiteralPath $InstallDir -File | Unblock-File
Write-Ok 'Executáveis copiados; main e zone ligados à pasta do jogo (nada foi copiado nem alterado no jogo)'

# --- 3. Vídeo ------------------------------------------------------------------------------
Write-Step 'Tela'
$mode = [Bo1Kit.Monitor]::CurrentMode([System.Windows.Forms.Screen]::PrimaryScreen.DeviceName)
if (-not $Resolution) { $Resolution = "$($mode[0])x$($mode[1])" }
if (-not $Refresh) { $Refresh = $mode[2] }
$launch = "+set r_fullscreen 1 +set r_mode $Resolution +set r_displayRefresh `"$Refresh Hz`" +set com_maxfps $Refresh +set r_monitor 0 +set vid_xpos 0 +set vid_ypos 0"
Set-Content -LiteralPath (Join-Path $InstallDir 'launch-args.txt') -Value $launch -Encoding ASCII
Write-Ok "Tela cheia $Resolution a $Refresh Hz, FPS limitado a $Refresh"

# --- 4. Arte -------------------------------------------------------------------------------
Write-Step 'Gerando ícone e logo a partir dos arquivos do jogo'
$art = Join-Path $InstallDir 'art'
New-Item -ItemType Directory -Force -Path $art | Out-Null
$iconSrc = [Bo1Kit.IconExtractor]::Largest((Join-Path $GameDir 'BlackOps.exe'))
$icon = [Bo1Kit.Art]::Icon($iconSrc)
$icon.Save((Join-Path $art 'icon.png'), [System.Drawing.Imaging.ImageFormat]::Png)
[Bo1Kit.Art]::SaveIco($icon, (Join-Path $art 'icon.ico'))
$iconPath = Join-Path $art 'icon.ico'
Write-Ok 'Ícone com selo de split-screen'

function Get-SteamArt([string] $file, [string[]] $cacheNames) {
    # Primeiro o cache local do Steam (imagens que o Steam já baixou para o seu jogo), depois o servidor público de imagens da Steam.
    $out = Join-Path $art $file
    if ($steamRoot) {
        foreach ($n in $cacheNames) {
            foreach ($c in (Join-Path $steamRoot "appcache\librarycache\$Script:Bo1AppId\$n"), (Join-Path $steamRoot "appcache\librarycache\${Script:Bo1AppId}_$n")) {
                if (Test-Path -LiteralPath $c) { Copy-Item -LiteralPath $c -Destination $out -Force; return $out }
            }
        }
    }
    foreach ($n in $cacheNames) {
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -UseBasicParsing -Uri "https://cdn.cloudflare.steamstatic.com/steam/apps/$Script:Bo1AppId/$n" -OutFile $out
            return $out
        } catch { }
    }
    return $null
}

$capsule = $null
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $capsule = Join-Path $art 'capsule.jpg'
    Invoke-WebRequest -UseBasicParsing -Uri "https://cdn.cloudflare.steamstatic.com/steam/apps/$Script:Bo1AppId/library_600x900_2x.jpg" -OutFile $capsule
} catch { $capsule = Get-SteamArt 'capsule.jpg' @('library_600x900.jpg') }
$header = Get-SteamArt 'header.jpg' @('header.jpg')
$hero = Get-SteamArt 'hero.jpg' @('library_hero.jpg')
$logoSrc = Get-SteamArt 'logo-original.png' @('logo.png')
$logo = $null
if ($logoSrc) {
    $logoBmp = New-Object System.Drawing.Bitmap $logoSrc
    $logoImg = [Bo1Kit.Art]::Logo($logoBmp)
    $logoBmp.Dispose()
    $logo = Join-Path $art 'logo.png'
    $logoImg.Save($logo, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Ok 'Logo com a pílula SPLIT-SCREEN'
} else { Write-Warn2 'sem logo do jogo (Steam sem cache e sem internet); o resto segue' }
if (-not $capsule -or -not $hero) { Write-Warn2 'algumas capas do Steam não foram encontradas' }

# --- 5. Atalhos ----------------------------------------------------------------------------
Write-Step 'Atalhos'
$shell = New-Object -ComObject WScript.Shell
# Em teste (-TestSteamUserdata), os atalhos vão para uma pasta de teste e não substituem os reais.
$shortcutRoot = if ($TestSteamUserdata) { Join-Path $TestSteamUserdata '_atalhos' } else { $null }
$startDir = if ($shortcutRoot) { Join-Path $shortcutRoot 'MenuIniciar' } else { Join-Path ([Environment]::GetFolderPath('Programs')) 'Black Ops (OpenBLOPS)' }
New-Item -ItemType Directory -Force -Path $startDir | Out-Null
$games = @(
    @{ key = 'sp'; exe = 'OpenBLOPS.exe';    short = 'Black Ops Zumbis' },
    @{ key = 'mp'; exe = 'OpenBLOPS-MP.exe'; short = 'Black Ops Multiplayer' }
)
# Todos os atalhos abrem o iniciador (launch.ps1), que verifica atualizações e então abre o jogo.
$psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$launcher = Join-Path $InstallDir 'launch.ps1'
function Get-LauncherArgs([string] $key) { "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$launcher`" -Game $key" }
function New-LauncherShortcut([string] $path, [string] $key) {
    $lnk = $shell.CreateShortcut($path)
    $lnk.TargetPath = $psExe
    $lnk.Arguments = Get-LauncherArgs $key
    $lnk.WorkingDirectory = $InstallDir
    $lnk.IconLocation = "$iconPath,0"
    $lnk.WindowStyle = 7   # minimizado: evita piscar a janela do PowerShell
    $lnk.Save()
}
foreach ($g in $games) { New-LauncherShortcut (Join-Path $startDir "$($g.short).lnk") $g.key }
Write-Ok "Menu Iniciar > Black Ops (OpenBLOPS): abrem direto, sem Steam"

# --- 6. Steam ------------------------------------------------------------------------------
$runIds = @{}
if (-not $NoSteam -and ($steamRoot -or $TestSteamUserdata)) {
    Write-Step 'Adicionando ao Steam'
    if ($TestSteamUserdata) {
        $accounts = @(Get-ChildItem -LiteralPath $TestSteamUserdata -Directory | Where-Object { $_.Name -match '^\d+$' } | ForEach-Object Name)
        $userdata = $TestSteamUserdata; $wasRunning = $false
    } else {
        $accounts = @(Get-SteamAccounts $steamRoot)
        $userdata = Join-Path $steamRoot 'userdata'
        if ($accounts.Count) { $wasRunning = Stop-SteamClient $steamRoot -Yes:$Yes }
    }
    if (-not $accounts.Count) { Write-Warn2 'nenhuma conta do Steam neste PC; pulei esta parte' }
    $backupDir = Join-Path $InstallDir 'backup'
    foreach ($acc in $accounts) {
        $cfg = Join-Path $userdata "$acc\config"
        $vdfPath = Join-Path $cfg 'shortcuts.vdf'
        $grid = Join-Path $cfg 'grid'
        New-Item -ItemType Directory -Force -Path $grid, $backupDir | Out-Null
        if (Test-Path -LiteralPath $vdfPath) {
            Copy-Item -LiteralPath $vdfPath -Destination (Join-Path $backupDir ("shortcuts-$acc-" + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.vdf'))
        }
        $root = [Bo1Kit.Steam]::Load($vdfPath)
        foreach ($g in $games) {
            $name = $Script:ShortcutNames[$g.key]
            # appid antigo (outra pasta de instalação) para limpar a arte órfã
            $old = $root.Children | Where-Object { $_.Get('AppName') -and $_.Get('AppName').Text -eq $name } | ForEach-Object { $_.Get('appid').Int }
            $appid = [Bo1Kit.Steam]::Upsert($root, $name, $psExe, $InstallDir, $iconPath, (Get-LauncherArgs $g.key))
            foreach ($o in @($old)) { if ($o -and $o -ne $appid) { Remove-GridFiles $grid $o } }
            if ($capsule) { Copy-Item -LiteralPath $capsule -Destination (Join-Path $grid "${appid}p.jpg") -Force }
            if ($header)  { Copy-Item -LiteralPath $header  -Destination (Join-Path $grid "$appid.jpg") -Force }
            if ($hero)    { Copy-Item -LiteralPath $hero    -Destination (Join-Path $grid "${appid}_hero.jpg") -Force }
            if ($logo)    {
                Copy-Item -LiteralPath $logo -Destination (Join-Path $grid "${appid}_logo.png") -Force
                Set-Content -LiteralPath (Join-Path $grid "$appid.json") -Encoding ASCII -Value '{"nVersion":1,"logoPosition":{"pinnedPosition":"BottomLeft","nWidthPct":36,"nHeightPct":62}}'
            }
            $runIds[$g.key] = [Bo1Kit.Steam]::RunGameId($appid)
        }
        [Bo1Kit.Steam]::Save($root, $vdfPath)
        Write-Ok "Biblioteca do Steam: 2 jogos com capa, ícone e logo"
    }
    if ($wasRunning) { Start-SteamClient $steamRoot; Write-Info 'Steam aberto de novo' }
}

$desktop = if ($shortcutRoot) { Join-Path $shortcutRoot 'AreaDeTrabalho' } else { [Environment]::GetFolderPath('Desktop') }
New-Item -ItemType Directory -Force -Path $desktop | Out-Null
foreach ($g in $games) {
    $url = Join-Path $desktop "$($g.short).url"
    $lnkPath = Join-Path $desktop "$($g.short).lnk"
    if ($runIds[$g.key]) {
        if (Test-Path -LiteralPath $lnkPath) { Remove-Item -LiteralPath $lnkPath -Force }
        Set-Content -LiteralPath $url -Encoding ASCII -Value @('[InternetShortcut]', "URL=steam://rungameid/$($runIds[$g.key])", "IconFile=$iconPath", 'IconIndex=0')
    } else {
        if (Test-Path -LiteralPath $url) { Remove-Item -LiteralPath $url -Force }
        New-LauncherShortcut $lnkPath $g.key
    }
}
Write-Ok ('Área de Trabalho: ' + ($(if ($runIds.Count) { 'abrem pelo Steam (controles do Steam funcionam)' } else { 'abrem direto' })))

Write-Host "`nPronto. Split-screen: ligue 2 controles e escolha SPLIT SCREEN no menu de Zumbis ou Multiplayer." -ForegroundColor Green
