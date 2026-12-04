<#
.SYNOPSIS
  Publica uma release do kit: valida, gera o zip, cria a tag e a release no GitHub e confere o download.

.DESCRIPTION
  Precisa do git e do gh logados com permissão de escrita no repositório, e da árvore limpa (tudo commitado).
  1. Ajusta a linha "kit: vX.Y.Z" do VERSION.txt para -Version e commita, se mudou
  2. Roda tests\validate.ps1 (repassa -SourceDir, -GameDir e -Game); para se algo falhar
  3. Gera o zip com git archive (sem .github, relay, dev e tests) e confere CRLF nos scripts e os executáveis
  4. Envia o branch, cria a tag e a release com -Notes (texto ou arquivo .md) e o zip
  5. Baixa o zip publicado e compara o SHA-256 com o local
  O iniciador dos jogadores oferece a versão nova assim que ela vira a release mais recente (Latest).
  Título = só o número da versão. Estável: vX.Y.Z (Latest). Teste: vX.Y.Z-beta.N (Pre-release, não chega aos jogadores).

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File dev\release.ps1 -Version v1.4.1 -Notes 'Fix: ...'
#>
param(
    [Parameter(Mandatory)] [ValidatePattern('^v\d+\.\d+\.\d+(-(alpha|beta|rc)\.\d+)?$')] [string] $Version,   # ex.: v1.6.0 (estável) ou v1.6.0-beta.1 (teste)
    [Parameter(Mandatory)] [string] $Notes,
    [string] $SourceDir,
    [string] $GameDir,
    [switch] $Game,
    [switch] $DryRun   # valida e gera o zip, sem commit, tag nem publicação
)

$ErrorActionPreference = 'Stop'
$kit = Split-Path $PSScriptRoot -Parent
$repo = 'murilomattioli/openblops-kit'
Set-Location $kit
function Step([string] $t) { Write-Host "`n==> $t" -ForegroundColor Cyan }
function Invoke-Git { & git.exe @args; if ($LASTEXITCODE) { throw "git $($args -join ' ') falhou" } }

Step 'Árvore e versão'
if (& git status --porcelain) { throw 'Há mudanças sem commit. Commite antes da release.' }
if (-not $DryRun -and (& git tag --list $Version)) { throw "A tag $Version já existe." }
$latest = (& gh release view -R $repo --json tagName -q .tagName 2>$null)
# Versão de teste (-alpha.N, -beta.N, -rc.N): sai como Pre-release e não vira Latest, então a atualização automática
# (que segue releases/latest) não a oferece aos jogadores. Só a versão estável recebe o selo Latest.
$isTest = $Version -match '-'
$core = [version](($Version -replace '-.*$', '').TrimStart('v'))
if (-not $DryRun -and -not $isTest -and $latest -and ($core -le [version]$latest.TrimStart('v'))) { throw "$Version não é maior que a release estável atual ($latest)." }
$vfile = Join-Path $kit 'VERSION.txt'
$text = [IO.File]::ReadAllText($vfile)
$new = [regex]::Replace($text, '(?m)^kit: v[0-9.]+', "kit: $Version")
if ($new -ne $text -and -not $DryRun) {
    [IO.File]::WriteAllText($vfile, $new)
    Invoke-Git add VERSION.txt
    Invoke-Git commit -q -m "🔖 chore(release): $Version"
}

Step 'Validação'
$vargs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $kit 'tests\validate.ps1'))
if ($SourceDir) { $vargs += '-SourceDir', $SourceDir }
if ($GameDir) { $vargs += '-GameDir', $GameDir }
if ($Game) { $vargs += '-Game' }
& powershell.exe @vargs
if ($LASTEXITCODE) { throw 'A validação falhou; nada foi publicado.' }

Step 'Zip'
$out = Join-Path $env:TEMP "openblops-kit-release-$Version"
Remove-Item -Recurse -Force $out -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $out | Out-Null
$zip = Join-Path $out 'openblops-kit.zip'
Invoke-Git archive --format=zip --prefix=openblops-kit/ -o $zip HEAD -- . ':!.github' ':!relay' ':!dev' ':!tests' ':!.gitignore' ':!.gitattributes'
Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $out 'x')
$x = Join-Path $out 'x\openblops-kit'
foreach ($f in Get-ChildItem -LiteralPath $x -Recurse -File | Where-Object { $_.Extension -in '.ps1', '.bat', '.cs' }) {
    $bytes = [IO.File]::ReadAllBytes($f.FullName)
    for ($i = 0; $i -lt $bytes.Length; $i++) { if ($bytes[$i] -eq 10 -and ($i -eq 0 -or $bytes[$i - 1] -ne 13)) { throw "$($f.Name) tem quebra de linha LF no zip" } }
}
$v = Get-Content -Raw (Join-Path $x 'VERSION.txt')
foreach ($exe in 'OpenBLOPS.exe', 'OpenBLOPS-MP.exe') {
    $h = (Get-FileHash (Join-Path $x "bin\$exe")).Hash.ToLower()
    if ($v -notmatch "sha256 $h") { throw "$exe do zip não bate com o VERSION.txt" }
}
$sum = (Get-FileHash $zip).Hash.ToLower()
Write-Host "    $sum  openblops-kit.zip"

if ($DryRun) { Write-Host "`nEnsaio: zip em $zip; nada foi publicado." -ForegroundColor Green; exit 0 }
Step 'Publicação'
$branch = (& git rev-parse --abbrev-ref HEAD).Trim()
Invoke-Git push -q origin $branch
Invoke-Git tag $Version
Invoke-Git push -q origin $Version
$body = if (Test-Path -LiteralPath $Notes) { Get-Content -Raw -Encoding UTF8 -LiteralPath $Notes } else { $Notes }
$body += @"


---

Local split-screen and co-op kit for **Call of Duty: Black Ops** on PC, installed on top of your own Steam copy. Download ``openblops-kit.zip`` below, extract it and double-click ``install``. Players with the kit get this version through the update prompt. Guide: [README](https://github.com/$repo#readme) · [README.pt-BR](https://github.com/$repo/blob/main/README.pt-BR.md).

### Checksum
``````text
$sum  openblops-kit.zip
``````
"@
$notesFile = Join-Path $out 'notes.md'
Set-Content -LiteralPath $notesFile -Value $body -Encoding UTF8
if ($isTest) {
    & gh release create $Version $zip -R $repo --title $Version --notes-file $notesFile --prerelease --latest=false
} else {
    & gh release create $Version $zip -R $repo --title $Version --notes-file $notesFile --latest
}
if ($LASTEXITCODE) { throw 'gh release create falhou' }

Step 'Conferência do download'
$dl = Join-Path $out 'dl'
& gh release download $Version -R $repo -D $dl
if ((Get-FileHash (Join-Path $dl 'openblops-kit.zip')).Hash.ToLower() -ne $sum) { throw 'O zip publicado é diferente do local.' }
Copy-Item $zip (Join-Path $kit 'dist\openblops-kit.zip') -Force -ErrorAction SilentlyContinue
Write-Host "`nPublicado: https://github.com/$repo/releases/tag/$Version" -ForegroundColor Green
