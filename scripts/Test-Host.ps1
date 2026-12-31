param(
    [ValidatePattern('^[a-zA-Z0-9_-]+$')]
    [string]$BuildName = 'build'
)

$ErrorActionPreference = 'Stop'
$source = "$PSScriptRoot/../tests/host"
$build = "$PSScriptRoot/../artifacts/host/builds/$BuildName"
foreach ($compiler in 'gcc.exe', 'g++.exe') {
    $target = & $compiler -dumpmachine
    if ($LASTEXITCODE -ne 0 -or $target -ne 'x86_64-w64-mingw32') {
        throw "$compiler のターゲットを確認してください。期待値は x86_64-w64-mingw32 です。"
    }
}

& cmake.exe -S $source -B $build -G Ninja -DCMAKE_BUILD_TYPE=Debug `
    "-DCMAKE_C_COMPILER=$((Get-Command gcc.exe).Source)" `
    "-DCMAKE_CXX_COMPILER=$((Get-Command g++.exe).Source)"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& cmake.exe --build $build --verbose
if ($LASTEXITCODE) { exit $LASTEXITCODE }

$results = New-Item -ItemType Directory "$PSScriptRoot/../artifacts/host/results/$([guid]::NewGuid())"
Write-Host "GoogleTest XML  $($results.FullName)"
$previousOutput = $env:GTEST_OUTPUT
try {
    $env:GTEST_OUTPUT = "xml:$($results.FullName)\"
    & ctest.exe --test-dir $build --no-tests=error --verbose
    $code = $LASTEXITCODE
} finally {
    $env:GTEST_OUTPUT = $previousOutput
}

foreach ($name in 'host_smoke', 'host_led', 'host_button') {
    $file = Join-Path $results.FullName "$name.xml"
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "試験結果がありません。$file"
    }
    [xml]$report = Get-Content -LiteralPath $file -Raw -Encoding UTF8
    if ($report.SelectNodes('/testsuites/testsuite/testcase[@status="run"]').Count -eq 0) {
        throw "実行した試験が0件です。$file"
    }
}
exit $code
