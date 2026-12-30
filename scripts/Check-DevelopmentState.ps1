[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

function Read-RepositoryGit {
    param([string]$Path, [string[]]$Arguments)
    $lines = & git --no-optional-locks -C $Path @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Git の確認に失敗しました ($Path / $Arguments)" }
    $lines
}

$entry = Read-RepositoryGit $root @('ls-tree', 'HEAD', '--', 'RX-mtkernel_3')
if ($entry -notmatch '^160000 commit ([0-9a-f]+)') { throw '親の HEAD に子の参照がありません。' }
$expected = $Matches[1]
foreach ($name in '.', 'RX-mtkernel_3') {
    $path = Join-Path $root $name
    if (!(Test-Path -LiteralPath (Join-Path $path '.git'))) {
        Write-Output "$name は未初期化です。"
        continue
    }
    $head = Read-RepositoryGit $path @('rev-parse', 'HEAD')
    $changes = @(Read-RepositoryGit $path @('status', '--porcelain=v1', '--untracked-files=all'))
    $origin = Read-RepositoryGit $path @('remote', 'get-url', 'origin')
    [pscustomobject]@{
        Repository = $name
        Origin = $origin -replace '://[^/]*@', '://' -replace '[?#].*$', ''
        Head = $head
        Branch = Read-RepositoryGit $path @('status', '--short', '--branch', '--untracked-files=no') | Select-Object -First 1
        Clean = ($changes.Count -eq 0)
        Changes = $changes
        RecordedChild = $expected
        ChildMatches = if ($name -ne '.') { $head -eq $expected }
    }
}
