[CmdletBinding()]
param(
    [switch]$RequireTargetTools
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$labRoot = Split-Path -Parent $PSScriptRoot

function Find-Executable {
    param([string]$Name, [string[]]$Candidates = @())
    foreach ($candidate in $Candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            return (Get-Item -LiteralPath $candidate).FullName
        }
    }
    $command = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($command) { return $command.Source }
    return $null
}

function New-ToolRecord {
    param([string]$Name, [AllowNull()][string]$Path)
    $version = $null
    if ($Path) { $version = (Get-Item -LiteralPath $Path).VersionInfo.FileVersion }
    [PSCustomObject]@{
        Name = $Name
        Status = $(if ($Path) { 'FOUND' } else { 'NOT_FOUND' })
        Path = $Path
        FileVersion = $version
    }
}

$renesasRoot = Join-Path ${env:ProgramFiles(x86)} 'Renesas Electronics\CS+\CC'
$csCandidates = @(Join-Path $renesasRoot 'CubeSuiteW+.exe')
if ($env:CSPLUS_EXE) { $csCandidates = @($env:CSPLUS_EXE) }
$ccBins = @()
if ($env:CCRX_BIN) {
    $ccBins = @($env:CCRX_BIN)
} else {
    $ccRoot = Join-Path $renesasRoot 'CC-RX'
    if (Test-Path -LiteralPath $ccRoot) {
        $ccBins = @(Get-ChildItem -LiteralPath $ccRoot -Directory |
            Where-Object { $_.Name -match '^V\d+\.\d+\.\d+$' } |
            Sort-Object { [version]$_.Name.Substring(1) } -Descending |
            ForEach-Object { Join-Path $_.FullName 'bin' })
    }
}

# Also locate existing e2 studio utilities without changing PATH or running them.
$cmakeCandidates = @()
$ninjaCandidates = @()
$raRoot = Join-Path $env:SystemDrive 'Renesas\RA'
if (Test-Path -LiteralPath $raRoot) {
    foreach ($installation in Get-ChildItem -LiteralPath $raRoot -Directory) {
        $pluginRoot = Join-Path $installation.FullName 'eclipse\plugins'
        if (Test-Path -LiteralPath $pluginRoot) {
            $cmakeCandidates += @(Get-ChildItem -Path (Join-Path $pluginRoot 'com.renesas.ide.exttools.cmake*') -Directory |
                ForEach-Object { Join-Path $_.FullName 'cmake\bin\cmake.exe' })
            $ninjaCandidates += @(Get-ChildItem -Path (Join-Path $pluginRoot 'com.renesas.ide.exttools.ninja*') -Directory |
                ForEach-Object { Join-Path $_.FullName 'n\ninja.exe' })
        }
    }
}

$tools = @(
    New-ToolRecord 'Git' (Find-Executable 'git.exe')
    New-ToolRecord 'GitHub CLI (gh)' (Find-Executable 'gh.exe')
    New-ToolRecord 'CS+' (Find-Executable 'CubeSuiteW+.exe' $csCandidates)
    New-ToolRecord 'CC-RX compiler' (Find-Executable 'ccrx.exe' @($ccBins | ForEach-Object { Join-Path $_ 'ccrx.exe' }))
    New-ToolRecord 'CC-RX assembler' (Find-Executable 'asrx.exe' @($ccBins | ForEach-Object { Join-Path $_ 'asrx.exe' }))
    New-ToolRecord 'CC-RX linker' (Find-Executable 'rlink.exe' @($ccBins | ForEach-Object { Join-Path $_ 'rlink.exe' }))
    New-ToolRecord 'CMake' (Find-Executable 'cmake.exe' $cmakeCandidates)
    New-ToolRecord 'CTest' (Find-Executable 'ctest.exe' @($cmakeCandidates | ForEach-Object { Join-Path (Split-Path -Parent $_) 'ctest.exe' }))
    New-ToolRecord 'Ninja' (Find-Executable 'ninja.exe' $ninjaCandidates)
    New-ToolRecord 'Host C++ candidate: MSVC' (Find-Executable 'cl.exe')
    New-ToolRecord 'Host C++ candidate: GCC' (Find-Executable 'g++.exe')
    New-ToolRecord 'Host C++ candidate: Clang' (Find-Executable 'clang++.exe')
)

$serialStatus = 'OK'
$serialMethod = 'Win32_SerialPort'
$serialError = $null
$serialPorts = @()
try {
    $serialPorts = @(Get-CimInstance -ClassName Win32_SerialPort -ErrorAction Stop |
        Select-Object DeviceID, Name)
} catch {
    $serialStatus = 'QUERY_FAILED'
    $serialError = $_.Exception.Message
    try {
        $serialPorts = @([System.IO.Ports.SerialPort]::GetPortNames() |
            ForEach-Object { [PSCustomObject]@{ DeviceID = $_; Name = $null } })
        $serialStatus = 'FALLBACK_OK'
        $serialMethod = 'System.IO.Ports.SerialPort.GetPortNames'
    } catch {
        $serialError += '; fallback: ' + $_.Exception.Message
    }
}

$sourcePath = Join-Path $labRoot 'RX-mtkernel_3'
$sourceState = if (Test-Path -LiteralPath (Join-Path $sourcePath '.git')) { 'GIT_PRESENT' }
    elseif (Test-Path -LiteralPath $sourcePath) { 'DIRECTORY_WITHOUT_GIT' }
    else { 'NOT_CLONED' }
$requiredNames = @('Git', 'CS+', 'CC-RX compiler', 'CC-RX assembler', 'CC-RX linker')
$missing = @($tools | Where-Object { $_.Name -in $requiredNames -and $_.Status -ne 'FOUND' } |
    Select-Object -ExpandProperty Name)
$report = [PSCustomObject]@{
    GeneratedAt = (Get-Date).ToString('o')
    Workspace = $labRoot
    PowerShellVersion = $PSVersionTable.PSVersion.ToString()
    Tools = $tools
    MissingTargetTools = $missing
    Source = [PSCustomObject]@{ Path = $sourcePath; Status = $sourceState }
    Serial = [PSCustomObject]@{ Status = $serialStatus; Method = $serialMethod; Ports = $serialPorts; Error = $serialError }
    Scope = 'File discovery only; license, host compiler target, build and hardware are not validated.'
}
$artifactDir = Join-Path $labRoot 'artifacts'
$null = New-Item -ItemType Directory -Path $artifactDir -Force
$reportPath = Join-Path $artifactDir 'environment.json'
$report | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $reportPath -Encoding UTF8
$tools | Format-Table Name, Status, Path -AutoSize | Out-Host
Write-Host "Source: $sourceState"
Write-Host "Serial query: $serialStatus; method: $serialMethod; ports: $($serialPorts.Count)"
if ($serialError) { Write-Host "Serial query error: $serialError" }
Write-Host "Report: $reportPath"
Write-Host $report.Scope
if ($RequireTargetTools -and $missing.Count -gt 0) {
    Write-Host "Missing target tools: $($missing -join ', ')"
    exit 1
}
exit 0
