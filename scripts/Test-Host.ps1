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
& ctest.exe --test-dir $build --no-tests=error --verbose
exit $LASTEXITCODE
