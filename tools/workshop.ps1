# Makes the signed Workshop folder out of the build you tested, in dist\workshop\Lodestar.
# Uploads nothing. Run: powershell -ExecutionPolicy Bypass -File tools\workshop.ps1
param(
    [string]$Tested = (Join-Path $HOME 'Lodestar\@Lodestar_Test'),
    [string]$Tools = ''
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$link = 'https://github.com/ColonelAxe/Lodestar'

$pbo = Join-Path $Tested 'addons/lodestar_main.pbo'
if (!(Test-Path -LiteralPath $pbo)) { throw "No Lodestar build in $Tested. Unpack the newest test zip first." }
$mod = [IO.File]::ReadAllText((Join-Path $Tested 'mod.cpp'))
if ($mod -notmatch 'tooltip\s*=\s*"([^"]+)"') { throw 'No version in mod.cpp.' }
$version = $Matches[1]

# Arma 3 Tools can be in any Steam library.
if (!$Tools) {
    $libraries = @('C:/Program Files (x86)/Steam')
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $libraries += $steam
        $list = Join-Path $steam 'steamapps/libraryfolders.vdf'
        if (Test-Path -LiteralPath $list) {
            $libraries += [regex]::Matches([IO.File]::ReadAllText($list), '"path"\s+"([^"]+)"') | ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' }
        }
    }
    $Tools = $libraries | ForEach-Object { "$_/steamapps/common/Arma 3 Tools" } | Where-Object { Test-Path -LiteralPath "$_/DSSignFile/DSSignFile.exe" } | Select-Object -First 1
    if (!$Tools) { throw 'Arma 3 Tools not found. Install it from Steam: Library, Tools, Arma 3 Tools.' }
}
$sign = Join-Path $Tools 'DSSignFile'

# One key for every Lodestar version, so servers only add it once. An existing key is never replaced.
$keys = Join-Path $root '.keys'
$private = Join-Path $keys 'Lodestar.biprivatekey'
$public = Join-Path $keys 'Lodestar.bikey'
if ((Test-Path -LiteralPath $private) -ne (Test-Path -LiteralPath $public)) { throw 'Only half of the Lodestar key is in .keys. Restore the other half first.' }
if (!(Test-Path -LiteralPath $private)) {
    New-Item -ItemType Directory -Force $keys | Out-Null
    Push-Location $keys
    try { & (Join-Path $sign 'DSCreateKey.exe') 'Lodestar' } finally { Pop-Location }
    if (!(Test-Path -LiteralPath $private) -or !(Test-Path -LiteralPath $public)) { throw 'Making the key failed.' }
}

# Build beside the old folder, so a failure leaves the last good one alone.
$out = Join-Path $root 'dist/workshop/Lodestar'
$new = "$out.new"
$backup = Join-Path $root 'dist/backup/Lodestar'
if (Test-Path -LiteralPath $new) { Remove-Item -LiteralPath $new -Recurse -Force }
New-Item -ItemType Directory -Force "$new/addons", "$new/keys" | Out-Null
Copy-Item -LiteralPath $pbo -Destination "$new/addons"
Copy-Item -LiteralPath $public -Destination "$new/keys"
foreach ($file in 'LICENSE', 'README.md', 'MISSIONS.md') { Copy-Item -LiteralPath (Join-Path $root $file) -Destination $new }
if ($mod -notmatch '(?m)^\s*action\s*=') { $mod = $mod.TrimEnd() + "`r`nactionName = `"GitHub`";`r`naction = `"$link`";`r`n" }
[IO.File]::WriteAllText("$new/mod.cpp", $mod)

& (Join-Path $sign 'DSSignFile.exe') $private "$new/addons/lodestar_main.pbo"
if ($LASTEXITCODE -or !(Test-Path "$new/addons/*.bisign")) { throw 'Signing failed.' }
& (Join-Path $sign 'DSCheckSignatures.exe') "$new/addons" "$new/keys"
if ($LASTEXITCODE) { throw 'The signature is not right.' }
$bad = @(Get-ChildItem $new -Recurse -File | Where-Object { $_.Extension -notin '.pbo', '.bisign', '.bikey', '.cpp', '.md', '' })
if ($bad) { throw "These files must not be uploaded: $($bad.Name -join ', ')" }

if (Test-Path -LiteralPath $out) {
    if (Test-Path -LiteralPath $backup) { Remove-Item -LiteralPath $backup -Recurse -Force }
    New-Item -ItemType Directory -Force (Split-Path -Parent $backup) | Out-Null
    Move-Item -LiteralPath $out -Destination $backup
}
Move-Item -LiteralPath $new -Destination $out
"DONE: $version is signed and ready. Nothing is uploaded yet."
"Folder to upload: $out"
"Publisher: $(Join-Path $Tools 'Publisher')"
