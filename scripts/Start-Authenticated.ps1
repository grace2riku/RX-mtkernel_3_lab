# Run only in the user's normal PowerShell process, before starting Codex.
# The child session and its subprocesses inherit GH_TOKEN.
$ErrorActionPreference = 'Stop'
$gh = Join-Path $env:ProgramFiles 'GitHub CLI\gh.exe'
$launcher = Join-Path $env:APPDATA 'npm\codex.cmd'
if ($env:CODEX_SANDBOX_NETWORK_DISABLED -or $env:CODEX_PERMISSION_PROFILE) {
    throw 'Run codex from a normal VS Code terminal.'
}
if (!(Test-Path -LiteralPath $gh -PathType Leaf)) { throw 'GitHub CLI not found.' }
if (!(Test-Path -LiteralPath $launcher -PathType Leaf)) { throw 'Codex launcher not found.' }

$ghConfig = Join-Path $env:APPDATA 'GitHub CLI'
$profileConfig = "{extends=':workspace',filesystem={'$ghConfig'='read'},network={enabled=true,domains={'github.com'='allow','api.github.com'='allow','codeload.github.com'='allow','raw.githubusercontent.com'='allow'}}}"
$options = @(
    '-c', "permissions.rx-github=$profileConfig"
    '-c', "default_permissions='rx-github'"
    '-c', 'features.network_proxy=true'
    '-c', "tui.status_line=['model-with-reasoning','current-dir','model','project-name','git-branch','context-remaining','context-used']"
)
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
$env:GH_DEBUG = $null
$env:GH_PROMPT_DISABLED = '1'
$env:GH_NO_UPDATE_NOTIFIER = '1'
$env:GH_TOKEN = $null
$env:GITHUB_TOKEN = $null
try {
    # Capture stdout directly. Never put credentials in arguments or files.
    $env:GH_TOKEN = & $gh auth token --hostname github.com --user grace2riku
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($env:GH_TOKEN)) {
        throw 'Could not use the existing grace2riku login. Check gh auth status.'
    }
    $login = & $gh api user --hostname github.com --jq .login
    if ($LASTEXITCODE -ne 0 -or $login -ne 'grace2riku') {
        throw 'GitHub account verification failed. Codex was not started.'
    }
    Write-Host 'GitHub: grace2riku (GH_TOKEN inherited by child processes)'
    & $launcher @options @args
    $result = $LASTEXITCODE
} finally {
    $env:GH_TOKEN = $null
}
exit $result
