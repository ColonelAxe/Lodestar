# One command: check models, build, sign, verify and package the beta. Does not start Arma, push or publish.
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
if (!(Get-Command hemtt -ErrorAction SilentlyContinue)) {throw 'HEMTT was not found. Install it with: winget install hemtt, then open a new PowerShell window.'}
Push-Location $root
try {
    & (Join-Path $PSScriptRoot 'verify-toc-models.ps1')
    & hemtt build --no-bin
    if ($LASTEXITCODE -ne 0) {throw 'The HEMTT build failed.'}
    & (Join-Path $PSScriptRoot 'sign-beta.ps1')
    & (Join-Path $PSScriptRoot 'package.ps1')
} finally {Pop-Location}
