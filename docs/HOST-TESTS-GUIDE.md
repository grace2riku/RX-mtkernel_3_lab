# GoogleTest＋FFF でテストを追加・削除する

Issue #2 の最小試験（親 a0d661e）をコピーして練習する。基板と子リポジトリは使わない。元の試験は整数 42 が下位関数に1回渡ることを確認する。今回は 0 と負数を使って、値の扱いを別の角度から調べる。

| やりたいこと | 変更するもの | CMakeLists.txt |
| --- | --- | --- |
| 同じファイルでケースを増減 | `TEST_F` または `TEST` のブロック | 変更なし |
| 別の観点のテストを別ファイルに分ける | 新規の .cpp | `add_executable` に追加 |
| テストファイルを廃止 | 不要な .cpp。共有している定義は先に移す | 同じ行からファイル名を削除 |
| 追加の C 関数を試験 | .h、.c、テスト用 .cpp | .c と .cpp を追加 |

## 1. 作業用コピーを作る

[Windows の最小試験](HOST-TESTS.md#windows-の最小試験)に沿って WinLibs の PATH と依存 ZIP 2件を準備する。VS Code では親フォルダを開く。設定 `cmake.sourceDirectory` は親直下の `tests/host` を指すので、練習では以下の PowerShell コマンドでコピー側をビルドする。

親のルートで次のブロックを実行する。繰り返す場合は `practice-01` を未使用の名前に変える。

```powershell
$ErrorActionPreference='Stop'
$lab = 'artifacts/practice-01'
if (Test-Path $lab) { throw '練習用フォルダは既にあります。' }
New-Item -ItemType Directory "$lab/tests","$lab/scripts","$lab/artifacts/host/cache" | Out-Null
git archive --format=zip --output="$lab/practice.zip" a0d661e -- tests/host scripts/Test-Host.ps1
if ($LASTEXITCODE) { throw '親の履歴に a0d661e が必要です。' }
Expand-Archive "$lab/practice.zip" -DestinationPath $lab
Copy-Item artifacts/host/cache/*.zip "$lab/artifacts/host/cache"
Set-Location $lab
function Invoke-HostPractice {
    powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Test-Host.ps1
    if ($LASTEXITCODE -ne 0) { throw '試験に失敗しました。' }
}
Invoke-HostPractice
```

以降は同じ端末を使い、**編集先はすべて `artifacts/practice-01/tests/host/`** とする。端末は `artifacts/practice-01` に移動済み。各変更を保存して `Invoke-HostPractice` を実行すると、CMake の構成、ビルド、CTest の実行が順に進む。

## 2. 基準の1件を読む

`forward_test.cpp` → `forward.c` の `forward_value(42)` → FFF が用意する `write_value(42)` の順に呼び出す。`forward.h` の `extern "C"` が C++ と C の関数名をそろえる。

```text
[ RUN      ] ForwardTest.WritesValueOnce
[       OK ] ForwardTest.WritesValueOnce (0 ms)
[  PASSED  ] 1 test.
1/1 Test #1: host_smoke ... Passed
```

GoogleTest の `[ RUN ]` で実行された名前、`[ PASSED ]` で合格したケース数を確認する。CTest には実行ファイル `host_smoke` を1件登録しているため、ケースを増やしても `1/1` と表示される。削除後も残すケースが実行されたか、名前まで確認する。

## 3. 同じファイルでケースを追加・削除する

`forward_test.cpp` の末尾に次を追記する。既存の `ForwardTest` を使うので、どちらのテストも実行前に `SetUp()` で fake の状態と履歴がリセットされる。

```cpp
TEST_F(ForwardTest, WritesZero)
{
    forward_value(0);
    EXPECT_EQ(1u, write_value_fake.call_count);
    EXPECT_EQ(0, write_value_fake.arg0_val);
}
```

1. 保存して `Invoke-HostPractice`。元のケースと `ForwardTest.WritesZero` の2件が合格する。引数の初期値も 0 なので、呼出し回数の検証が重要になる。
2. 追加した `TEST_F(ForwardTest, WritesZero)` から閉じ波括弧までを削除する。共通のクラスと fake は残す。
3. 保存して `Invoke-HostPractice`。元の1件だけに戻る。この節では CMake の編集は不要。

## 4. 別ファイルで負数の符号を確認する

新しい `sign_test.cpp` に次を保存する。既存ファイルにある fake を `DECLARE_FAKE_VOID_FUNC` で宣言し、同じ実行ファイルから共有する。

```cpp
#include <gtest/gtest.h>
#include "fff.h"
#include "forward.h"

DECLARE_FAKE_VOID_FUNC(write_value, int);

TEST(ForwardSign, KeepsNegativeValue)
{
    RESET_FAKE(write_value);
    FFF_RESET_HISTORY();
    forward_value(-7);
    EXPECT_EQ(1u, write_value_fake.call_count);
    EXPECT_EQ(-7, write_value_fake.arg0_val);
}
```

`CMakeLists.txt` の次の1行を置き換える。

```cmake
add_executable(host_smoke forward.c forward_test.cpp)
```

変更後

```cmake
add_executable(host_smoke forward.c forward_test.cpp sign_test.cpp)
```

`Invoke-HostPractice` で元のケースと `ForwardSign.KeepsNegativeValue` の2件が合格する。下位関数が -7 をそのまま受け取ったかを検証している。

### このケースだけを実行する

ビルド成功後に実行する。編集後は先に `Invoke-HostPractice` でビルドし直す。

```powershell
& .\artifacts\host\builds\build\host_smoke.exe --gtest_filter=ForwardSign.KeepsNegativeValue
$LASTEXITCODE
```

指定名の1件が合格し、終了コードが 0 になる。0件の場合は `--gtest_list_tests` に切り替えて登録名を確認する。

## 5. テストファイルを削除する

1. `add_executable` から `sign_test.cpp` を外し、節4の変更前の行に戻す。
2. コピー側の `sign_test.cpp` を削除する。すでに削除した場合は手順1だけ行う。
3. `Invoke-HostPractice` で `ForwardTest.WritesValueOnce` の1件だけに戻ったことを確認する。

**元の `forward_test.cpp` を先に削除する場合**は、残す `sign_test.cpp` の `DECLARE_FAKE_VOID_FUNC` の行を次の2行に置き換えてから、元ファイルの登録とファイルを削除する。これで共有定義が残る。

```cpp
DEFINE_FFF_GLOBALS;
FAKE_VOID_FUNC(write_value, int);
```

最後のテストを削除するときは、空の実行ファイルを残さず、そのターゲットの `add_executable`、`target_include_directories`、`target_link_libraries`、`add_test` も見直す。CTest の登録がなくなると、現行スクリプトは `--no-tests=error` で停止する。

## 6. 新しい C ファイルを試験する

節5で元の1件に戻した状態から、次の3ファイルを作る。

`increment.h`

```c
#ifdef __cplusplus
extern "C" {
#endif
unsigned increment(unsigned value);
#ifdef __cplusplus
}
#endif
```

`increment.c`

```c
#include "increment.h"
unsigned increment(unsigned value) { return value + 1u; }
```

`increment_test.cpp`

```cpp
#include <gtest/gtest.h>
#include "increment.h"

TEST(Increment, AddsOne)
{
    EXPECT_EQ(5u, increment(4u));
}
```

`add_executable` を次の行に置き換える。C の実装は独立してコンパイルし、C++ からヘッダを参照する。

```cmake
add_executable(host_smoke forward.c forward_test.cpp increment.c increment_test.cpp)
```

`Invoke-HostPractice` で元のケースと `Increment.AddsOne` の2件が合格する。練習後はこの行を節4の変更前に戻し、作成した3ファイルを削除する。再実行して元の1件の合格を確認する。

## 7. fake を保守する

- **追加**　下位関数のヘッダで戻り値と引数を確認する。戻り値が void なら `FAKE_VOID_FUNC`、値を返すなら `FAKE_VALUE_FUNC` で定義する。各ケースの前に `RESET_FAKE(関数名)` と `FFF_RESET_HISTORY()` を実行する。
- **変更**　関数の型を変えたら、ヘッダ、fake 定義、別ファイルの宣言、期待値を一緒に更新する。複数のファイルから使う場合は宣言を共通ヘッダにまとめると管理しやすい。
- **削除**　呼出し元が残っていないか検索し、不要な宣言、定義、リセット、検証を取り除く。ほかの fake が使う `DEFINE_FFF_GLOBALS` は実行ファイルごとに1か所残す。

## 8. 困ったとき

| 症状 | 確認する箇所 |
| --- | --- |
| 新しいケースが出てこない | 保存先がコピー側か、.cpp が `add_executable` にあるか、再ビルドしたか |
| Cannot find source file | 削除済みのファイル名が CMake に残っていないか |
| multiple definition | 同じ fake や `DEFINE_FFF_GLOBALS` を複数の .cpp で定義していないか |
| undefined reference | .c の登録、C リンケージ、fake の定義元が残っているか |
| 2件目の呼出し回数が増える | 各ケースの実行前に fake と履歴を初期化したか |

練習を終えたら端末で `Set-Location ../..` を実行して親に戻る。練習用の変更は Git 管理外に残る。実際の変更では親の `tests/host/` を編集し、親から `scripts/Test-Host.ps1` を実行する。`git status --short` で新規・削除ファイルと CMake の差分を確認する。
