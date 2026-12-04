# Gera "Instalador Mods HN2.exe" com o UE4SS e os mods que estão instalados no jogo AGORA.
# Rode de novo sempre que mudar algum mod, para o instalador ficar igual ao seu jogo.
#   powershell -ExecutionPolicy Bypass -File Gerar_Instalador.ps1 [-Jogo "<pasta do jogo>"] [-Saida "<arquivo.exe>"]
param(
    [string]$Jogo = "",
    [string]$Saida = ""
)
$ErrorActionPreference = "Stop"
$fonte = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = Split-Path -Parent $fonte
if (-not $Saida) { $Saida = Join-Path $base "Instalador Mods HN2.exe" }
$readme = Join-Path $base "README.txt"
$src = Join-Path $fonte "Instalador.cs"

function Find-Game {
    $roots = @()
    foreach ($k in @(@("HKCU:\Software\Valve\Steam", "SteamPath"), @("HKLM:\SOFTWARE\WOW6432Node\Valve\Steam", "InstallPath"))) {
        try { $roots += (Get-ItemProperty $k[0] -ErrorAction Stop).($k[1]) } catch {}
    }
    $roots += "C:\Program Files (x86)\Steam"
    $libs = @()
    foreach ($r in $roots) {
        if (-not $r) { continue }
        $r = $r -replace '/', '\'
        if (Test-Path $r) { $libs += $r }
        $vdf = Join-Path $r "steamapps\libraryfolders.vdf"
        if (Test-Path $vdf) {
            foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"')) { $libs += ($m.Groups[1].Value -replace '\\\\', '\') }
        }
    }
    foreach ($l in $libs) {
        $g = Join-Path $l "steamapps\common\Hello Neighbor 2 Beta"
        if (Test-Path (Join-Path $g "HelloNeighbor2\Binaries\Win64\HelloNeighbor2-Win64-Shipping.exe")) { return $g }
    }
    return $null
}

if (-not $Jogo) { $Jogo = Find-Game }
if (-not $Jogo) { throw "Nao achei o Hello Neighbor 2 Beta. Use: Gerar_Instalador.ps1 -Jogo 'C:\...\Hello Neighbor 2 Beta'" }
$Jogo = (Resolve-Path $Jogo).Path.TrimEnd('\')
$win64 = Join-Path $Jogo "HelloNeighbor2\Binaries\Win64"
if (-not (Test-Path (Join-Path $win64 "ue4ss\UE4SS.dll"))) { throw "Nao tem UE4SS instalado em $win64" }
if (-not (Test-Path $readme)) { throw "Falta o README.txt em $base" }
Write-Host "Jogo: $Jogo"

# Arquivos do pacote (caminhos a partir da pasta Win64)
$files = New-Object System.Collections.Generic.List[string]
foreach ($f in @("dwmapi.dll", "ue4ss\UE4SS.dll", "ue4ss\UE4SS-settings.ini", "ue4ss\LICENSE")) {
    if (Test-Path (Join-Path $win64 $f)) { $files.Add($f) }
}
# O que os mods criam enquanto você joga é do seu jogo, não do mod: fica de fora
# (embaralhamento, relatórios, hora salva, logs). As barreiras tiradas com F8 (barreiras.txt) vão junto.
$skip = '^(randomizer.*|.*_report|.*_antigo|map_walked|daynight_state|estado|hidden_items.*|README_MODS)\.txt$|\.log$|\.bak$'
$modsDir = Join-Path $win64 "ue4ss\Mods"
Get-ChildItem -LiteralPath $modsDir -Recurse -File | Where-Object { $_.Name -notmatch $skip } | ForEach-Object {
    $files.Add($_.FullName.Substring($win64.Length + 1))
}

# Pacote .zip (vai dentro do .exe)
$tmp = Join-Path $env:TEMP ("hn2mods_build_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null
$zipPath = Join-Path $tmp "Payload.zip"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($rel in $files) {
        [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $win64 $rel), ($rel -replace '\\', '/'), [System.IO.Compression.CompressionLevel]::Optimal)
    }
    [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $readme, "ue4ss/README_MODS.txt", [System.IO.Compression.CompressionLevel]::Optimal)
} finally {
    $zip.Dispose()
}

# Compila o instalador (C# do .NET Framework, que já vem no Windows)
$csc = Join-Path $env:WINDIR "Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { $csc = Join-Path $env:WINDIR "Microsoft.NET\Framework\v4.0.30319\csc.exe" }
$out = & $csc /nologo /codepage:65001 /target:winexe /optimize+ "/out:$Saida" "/resource:$zipPath,Payload.zip" `
    /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll "$src" 2>&1
$code = $LASTEXITCODE
Remove-Item -LiteralPath $tmp -Recurse -Force
if ($code -ne 0) { $out | ForEach-Object { Write-Host $_ }; throw "Erro ao compilar o instalador" }

Write-Host ""
Write-Host ("Arquivos no pacote: {0} (+ README)" -f $files.Count)
$files | ForEach-Object { Write-Host ("  " + $_) }
Write-Host ""
Write-Host ("Instalador gerado: {0} ({1:N1} MB)" -f $Saida, ((Get-Item -LiteralPath $Saida).Length / 1MB))
