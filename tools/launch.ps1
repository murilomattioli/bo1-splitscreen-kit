<#
.SYNOPSIS
  Iniciador do kit: vê se há versão nova nas releases do GitHub, atualiza se a pessoa aceitar e abre o jogo.

.DESCRIPTION
  Fica na pasta de instalação (launch.ps1) e é o alvo dos atalhos do Steam, da Área de Trabalho e do Menu Iniciar.
  - Sem internet, GitHub fora do ar ou qualquer erro na verificação: abre o jogo normalmente.
  - A atualização troca só os arquivos do kit (install.ps1 -Update); não mexe no Steam nem nos atalhos.
  - Espera o jogo fechar, para o Steam manter o jogo "em execução" (Steam Input e sobreposição).
  - Crie um arquivo chamado "noupdate" na pasta de instalação para desligar a verificação.
#>
param(
    [ValidateSet('sp', 'mp')] [string] $Game = 'sp'
)

$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
$repo = 'murilomattioli/bo1-splitscreen-kit'
$log = Join-Path $dir 'update.log'

function Write-Log([string] $text) {
    try { Add-Content -LiteralPath $log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $text) -Encoding UTF8 } catch { }
}

function Get-InstalledTag {
    $file = Join-Path $dir 'VERSION.txt'
    if (Test-Path -LiteralPath $file) {
        $m = Select-String -LiteralPath $file -Pattern '^kit:\s*(v[0-9][0-9.]*)' | Select-Object -First 1
        if ($m) { return $m.Matches[0].Groups[1].Value }
    }
    return 'v0.0.0'
}

function ConvertTo-KitVersion([string] $tag) {
    try { return [version]($tag.TrimStart('v')) } catch { return [version]'0.0' }
}

function Show-Question([string] $text) {
    Add-Type -AssemblyName System.Windows.Forms
    $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true; ShowInTaskbar = $false }
    try {
        return [System.Windows.Forms.MessageBox]::Show($owner, $text, 'Black Ops Split-Screen Kit',
            [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Information)
    } finally { $owner.Dispose() }
}

if (-not (Test-Path -LiteralPath (Join-Path $dir 'noupdate'))) {
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" `
            -Headers @{ 'User-Agent' = 'bo1-splitscreen-kit' } -TimeoutSec 5
        $installed = Get-InstalledTag
        if ((ConvertTo-KitVersion $release.tag_name) -gt (ConvertTo-KitVersion $installed)) {
            $answer = Show-Question ("Há uma versão nova do kit: $($release.tag_name) (instalada: $installed).`n`n" +
                'Atualizar agora? Leva alguns segundos e o jogo abre em seguida.')
            if ($answer -eq [System.Windows.Forms.DialogResult]::Yes) {
                $asset = @($release.assets | Where-Object { $_.name -eq 'bo1-splitscreen-kit.zip' })[0]
                if (-not $asset) { throw "a release $($release.tag_name) não tem o bo1-splitscreen-kit.zip" }
                $tmp = Join-Path $env:TEMP ('bo1-splitscreen-kit-' + $release.tag_name)
                if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
                New-Item -ItemType Directory -Path $tmp | Out-Null
                $zip = Join-Path $tmp 'kit.zip'
                Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $zip -TimeoutSec 180
                Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
                $installer = Join-Path $tmp 'bo1-splitscreen-kit\install.ps1'
                & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $installer -Update -InstallDir $dir *>> $log
                if ($LASTEXITCODE) { throw "install.ps1 -Update terminou com código $LASTEXITCODE" }
                Write-Log "atualizado de $installed para $($release.tag_name)"
                Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
            } else {
                Write-Log "atualização para $($release.tag_name) recusada"
            }
        }
    } catch {
        Write-Log "verificação de atualização falhou: $($_.Exception.Message)"
    }
}

# Abre o jogo com as opções de tela gravadas pelo instalador e espera ele fechar.
$exe = Join-Path $dir $(if ($Game -eq 'mp') { 'OpenBLOPS-MP.exe' } else { 'OpenBLOPS.exe' })
$argsFile = Join-Path $dir 'launch-args.txt'
$gameArgs = if (Test-Path -LiteralPath $argsFile) { (Get-Content -Raw -LiteralPath $argsFile).Trim() } else { '' }
$process = if ($gameArgs) {
    Start-Process -FilePath $exe -ArgumentList $gameArgs -WorkingDirectory $dir -PassThru
} else {
    Start-Process -FilePath $exe -WorkingDirectory $dir -PassThru
}
$process.WaitForExit()
