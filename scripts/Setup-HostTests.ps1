$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$cache = "$PSScriptRoot/../artifacts/host/cache"
New-Item -ItemType Directory -Force $cache | Out-Null
$deps = Get-Content -Raw "$PSScriptRoot/../tests/host/dependencies.json" | ConvertFrom-Json
foreach ($dep in $deps) {
    $url = "https://codeload.github.com/$($dep.repo)/zip/$($dep.revision)"
    $zip = Join-Path $cache "$($dep.name)-$($dep.revision).zip"
    Write-Host $url
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile "$zip.part"
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath "$zip.part").Hash -ne $dep.sha256) {
        throw "$($dep.name) の SHA-256 が一致しません。"
    }
    Move-Item -Force -LiteralPath "$zip.part" -Destination $zip
}
