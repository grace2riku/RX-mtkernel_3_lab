#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
build=artifacts/host/builds/macos
if [[ ! -f RX-mtkernel_3/mtkernel_3/kernel/usermain/app/led.c ]]; then
    echo '親のルートで git submodule update --init RX-mtkernel_3 を実行してください。' >&2
    exit 1
fi
cmake -S tests/host -B "$build" -G Ninja -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_C_COMPILER="$(xcrun --find clang)" \
    -DCMAKE_CXX_COMPILER="$(xcrun --find clang++)"
cmake --build "$build"

mkdir -p artifacts/host/results
results=$(mktemp -d "$PWD/artifacts/host/results/macos.XXXXXX")
echo "GoogleTest XML  $results"
GTEST_OUTPUT="xml:$results/" ctest --test-dir "$build" --no-tests=error --verbose
for name in host_smoke host_led host_button; do
    file="$results/$name.xml"
    if [[ $(xmllint --xpath 'boolean(/testsuites/testsuite/testcase[@status="run"])' "$file") != true ]]; then
        echo "試験結果がないか実行件数が0件です。$file" >&2
        exit 1
    fi
done
