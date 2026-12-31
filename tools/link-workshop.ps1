# Puts the Workshop link in the README and sends it to GitHub, branch dev.
# Run: powershell -ExecutionPolicy Bypass -File tools\link-workshop.ps1 "<address of the Workshop page>"
param([Parameter(Mandatory = $true)][string]$Page)
$ErrorActionPreference = 'Stop'
function g { git @args; if ($LASTEXITCODE) { throw "Stopped at: git $args" } }
if ($Page -notmatch '^(?:https://steamcommunity\.com/(?:sharedfiles|workshop)/filedetails/\?(?:.*&)?id=)?(\d{8,12})(?:&.*)?$') { throw 'That is not a Workshop address.' }
$url = 'https://steamcommunity.com/sharedfiles/filedetails/?id=' + $Matches[1]
if ($Matches[1] -eq '3841083569') { throw 'That is the old SynapseOS page. Use the new Lodestar page.' }
Set-Location (Split-Path -Parent $PSScriptRoot)
if ((git branch --show-current) -ne 'dev') { throw 'Switch to dev first: git switch dev' }
if (git status --porcelain) { throw 'There are changes that are not on GitHub yet. Send Claude the output of: git status' }
$file = Join-Path (Get-Location).Path 'README.md'
$old = [IO.File]::ReadAllText($file)
$text = [regex]::Replace($old, '(?m)^\*\*Steam Workshop:\*\*[^\r\n]*', "**Steam Workshop:** [Lodestar]($url)")
if ($text -notmatch [regex]::Escape($url)) { throw 'No line for the Workshop link in README.md.' }
if ($text -eq $old) { 'DONE: the link was already there'; return }
[IO.File]::WriteAllText($file, $text)
g add README.md
g commit -q -m 'Add the Steam Workshop link'
g push origin dev
"DONE: GitHub now links to $url"
