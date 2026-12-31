# GoogleTest＋FFF 導入計画

[全体計画](PLAN.md)の推奨順は **GoogleTest＋FFF の最小環境 → A ホスト単体テスト5例 → B μT-Kernel システムコールの偽装6例 → NT-Shell → 性能調査 → RX630 移植**。

最小環境（[#1](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/1)）では、同じ LED 制御の C を [Windows](#windows-の最小試験) と GR-SAKURA で確認済み。別 PC での再現（#5）は未完了。[A-1 の仕様・手順と結果](BUTTON-DEBOUNCE.md)も参照。

## macOS のホスト試験

Windows と同じ `tests/host` と子の LED 制御とスイッチ判定を Apple Clang でビルドする。PowerShell、CS+、基板は不要。別の Windows PC での再現（#5）は別途確認する。

### 初回の準備

Xcode Command Line Tools がなければ `xcode-select --install` で導入する。Git、Python 3、CMake 3.24 以上、Ninja、curl、shasum、xmllint を使用する。Homebrew を利用している場合、不足しているツールは `brew install cmake ninja python` などで導入できる。

親をクローンしたディレクトリで、ネット接続中に次を実行する。子に未保存の作業がある場合は先に[作業手順](WORKFLOW.md)を確認する。

```bash
git submodule update --init RX-mtkernel_3
./scripts/setup-host-tests.sh
./scripts/test-host.sh
```

セットアップは [Windows と共通の固定版](../tests/host/dependencies.json) の GoogleTest と FFF を取得し、SHA-256 が一致した ZIP だけを `artifacts/host/cache/` に保存する。

### 日々の実行

```bash
./scripts/test-host.sh
```

子と ZIP がそろっていればオフラインで実行できる。依存の版が変わった場合や ZIP の欠落・ハッシュ不一致が出た場合は、接続してセットアップを再実行する。

Debug ビルド先は `artifacts/host/builds/macos/`。CTest の host_smoke、host_led、host_button が 3/3 合格し、表示された `artifacts/host/results/macos.*` 以下の XML に合計7件が記録される。試験失敗、XML 欠落、各実行ファイルの実行件数が0件の場合は非ゼロで終了する。

main 向け PR と main への push では [macOS のワークフロー](../.github/workflows/macos-host.yml) で同じ手順を実行する。Windows の必須チェックは従来どおり。

## Windows の最小試験

親の最小試験（#2）と子の LED 制御（#3）を一緒にビルドする。CS+ と基板は不要。別 PC で比較する場合は [LED 単体テストの再現手順（#5）](LED-REPRODUCTION.md) の親子の版を使う。

初回の合格後は[テストを追加・削除する手順書](HOST-TESTS-GUIDE.md)で、最小試験のコピーを使って練習できる。

### ツールの準備

[WinLibs の配布ページ](https://github.com/brechtsanders/winlibs_mingw/releases/tag/11.5.0posix-12.0.0-ucrt-r1) から `winlibs-x86_64-posix-seh-gcc-11.5.0-mingw-w64ucrt-12.0.0-r1.zip` を取得し、任意の短いパスに展開する。確認した構成は MinGW-w64 12.0.0、GCC／G++ 11.5.0（x86_64-w64-mingw32）、CMake／CTest 3.30.1、Ninja 1.12.1。Windows 11 の標準 DLL と UCRT に加え、試験実行には同梱の `libgcc_s_seh-1.dll`、`libstdc++-6.dll`、`libwinpthread-1.dll` が必要。bin を PATH の先頭に置き、ツールと DLL を同じ配布版から使う。

親のルートで Windows PowerShell 5.1 を開き、端末ごとに次を実行する。入力するのは展開した mingw64 内の bin フォルダのパス。PATH の変更はこの端末だけに有効。

```powershell
$bin = Read-Host 'WinLibs の mingw64\bin のパス'
$env:Path = "$bin;$env:Path"
gcc -dumpmachine
g++ -dumpmachine
gcc --version
g++ --version
cmake --version
ctest --version
ninja --version
```

### 初回取得と実行

初回はネット接続が必要。1行目の終了コード `$LASTEXITCODE` が 0 なら2行目に進む。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Setup-HostTests.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Test-Host.ps1
```

通常は2行目だけを実行する。CMake が ZIP の SHA-256 を照合し、Ninja が Debug でビルドする。CTest の `host_smoke`、`host_led`、`host_button` が 3/3 合格し、`$LASTEXITCODE` が 0 なら成功。`ForwardTest.WritesValueOnce` が C++ から C の `forward_value(42)` を呼び、FFF の `write_value` が1回、引数 42 で呼ばれたことを確認する。FFF に同梱された旧版の gtest ヘッダを避けるため、FFF からは `fff.h` だけを取り出す。

### LED 試験の判定

`host_led` は子の `mtkernel_3/kernel/usermain/app/led.c` を C としてビルドする。各ケースは新しい消灯状態で始め、FFF の fake と履歴をリセットする。#4 でも同じ led.c と led.h を使い、実出力を消灯にそろえてから開始する。

| LedTest のケース | led_write の戻り値 | 要求順 | 各 step 後の状態 |
| --- | --- | --- | --- |
| TurnsOnThenOff | 0, 0 | 点灯、消灯 | 点灯、消灯 |
| KeepsOffOnError | -7 | 点灯 | 消灯 |
| RetriesOnNextStep | -5, 0 | 点灯、点灯 | 消灯、点灯 |

各 step の戻り値は led_write と同じ。表示された `artifacts/host/results/<GUID>/` の host_smoke.xml（1件）、host_led.xml（3件）、host_button.xml（3件）で failures がすべて 0 であることを確認する。実行ごとに別フォルダを使う。

失敗を再現するには `tests/host/led_test.cpp` の `EXPECT_EQ(-7, led_step(&state))` の期待値だけを -8 に変えて再実行する。終了コードが非ゼロで host_led.xml の KeepsOffOnError に failure があることを確認し、-7 に戻して再実行する。新しい XML で全7件合格を確認する。

### オフライン再ビルド

ツールと親子のソースを用意し、生成物は `artifacts/host/cache/` の ZIP 2件だけを残せばよい。ネット接続なしで、未使用のビルド名を指定する。既定の `artifacts/host/builds/build/` は参照しない。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Test-Host.ps1 -BuildName offline
```

`artifacts/host/builds/offline/` に展開・ビルドし、同じ4ケースが合格する。キャッシュ不足やハッシュ不一致では自動取得せず停止する。接続後に初回取得をやり直す。不一致が続く場合は配布物を調査し、確認せずにハッシュを書き換えない。

### 依存の固定とライセンス

取得・照合の共通設定は [dependencies.json](../tests/host/dependencies.json)。下表のリンクはコミットを指定した ZIP。各 ZIP のルートにある LICENSE を保持する。

| 配布物 | 固定コミット | ZIP の SHA-256 |
| --- | --- | --- |
| [GoogleTest v1.15.2](https://codeload.github.com/google/googletest/zip/b514bdc898e2951020cbdca1304b75f5950d1f59) | `b514bdc898e2951020cbdca1304b75f5950d1f59` | `8c0ceafa3ea24bf78e3519b7846d99e76c45899aa4dac4d64e7dd62e495de9fd` |
| [FFF v1.1](https://codeload.github.com/meekrosoft/fff/zip/7e09f07e5b262b1cc826189dc5057379e40ce886) | `7e09f07e5b262b1cc826189dc5057379e40ce886` | `be5b2b9fe4e15cda55cbbb7b9955ec842d16eb1f4b714de36749f0f960e3204d` |

- [GoogleTest（BSD-3-Clause）](https://github.com/google/googletest/blob/b514bdc898e2951020cbdca1304b75f5950d1f59/LICENSE) のソース再配布では著作権表示、条件、免責を保持し、バイナリ再配布では同内容を添付文書などに掲載する。事前の書面許可なく Google Inc. や貢献者の名を製品の推奨・宣伝に使わない。
- [FFF（MIT）](https://github.com/meekrosoft/fff/blob/7e09f07e5b262b1cc826189dc5057379e40ce886/LICENSE) の複製または重要部分には Michael Long の著作権表示と許諾表示を含める。免責を含む LICENSE 全文を添付する。

## GitHub Actions での確認

[Host tests](../.github/workflows/windows-host.yml) は main 宛ての PR と main への push で動く。[main の保護設定](MAIN-RULESET.md) でジョブ `Windows host tests` を必須にしている。失敗したらログで原因を確認し、同じ PR の作業ブランチに修正を送る。

Windows Server 2022 の Windows PowerShell で、親に記録した子を取得し、[WinLibs の公開 SHA-256](https://github.com/brechtsanders/winlibs_mingw/releases/download/11.5.0posix-12.0.0-ucrt-r1/winlibs-x86_64-posix-seh-gcc-11.5.0-mingw-w64ucrt-12.0.0-r1.zip.sha256) から転記した固定値と配布 ZIP を照合して展開する。Setup-HostTests.ps1 で GoogleTest と FFF を取得・照合し、Test-Host.ps1 -BuildName ci で Debug ビルドと CTest、XML 検査を実行する。

PR の Checks から実行を開き、失敗時は最初に失敗したステップを確認する。試験後は成否にかかわらず Artifacts の `windows-host-results` に host_smoke.xml、host_led.xml、host_button.xml と CTest の LastTest.log などを保存する。試験開始前に失敗してファイルがない場合はステップのログを参照する。

CI で失敗の伝播を確認するには、検証用ブランチだけで KeepsOffOnError の期待値を -7 から -8 に変更し、ジョブの失敗と XML の失敗 1 件を確認する。期待値を戻して同じチェックの成功を確認する。CC-RX ビルド、GR-SAKURA の D2 点滅、割込み・スケジューリング・時間精度は別途ターゲット環境で確認する。

## 進め方と判定

| 段階 | 作るもの | 判定方法 |
| --- | --- | --- |
| 2A　Windows だけで開始 | CMake、GoogleTest、FFF と例1。基板、CS+、OS ヘッダは不要 | 正常・異常系に合格。意図的に期待値を1つ変えて失敗、XML と終了コードを確認し、戻して再合格 |
| 2B　同じ C を RX で実行 | 例1の実機用 LED 出力関数。既存タスクから呼ぶ | CC-RX でリビルドし混入検査に合格。実機で関数の実行と D2 点滅を確認 |
| 2C　別 PC で再現 | 初回構築手順、再実行コマンド、依存の固定記録 | 別メンバーが新規クローンから例1を実行。オフラインでも同じテスト名・件数・合否を確認。ここで Issue #1 の全項目を照合 |
| A [#21](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/21) | 組込みソフトウェアで有用なホスト単体テスト5例 | 入力や障害を再現し、正常時・境界・異常後の状態と出力を照合する |
| B [#22](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/22) | RX対応μT-Kernel 3.0 のシステムコールを FFF で偽装する6例 | PC で戻り値・出力引数・呼出し順を検証し、実機で本物のカーネルとタスクの動作を確認する |
| 任意　結果の集計 | 必要に応じ Python で XML を CSV に変換 | 成功・失敗・スキップの件数を原本と照合。欠落・壊れた XML を検出し、集計で試験失敗を上書きしない |

## Issue の分担

例1の導入は #1 のチェックリストで追跡する。各作業の Issue からも #1 を参照できる。

| 段階 | 作業名 | 前提 | この作業を閉じる条件 |
| --- | --- | --- | --- |
| 2A-1 [#2](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/2) | Windows で GoogleTest と FFF のビルドを確認する | なし | ツール・依存版、取得元、ライセンス、配置を確定。最小の C 関数と C++ テストで fake を1回呼び、CTest で成功。初回取得とオフライン再ビルドの手順を残す |
| 2A-2 [#3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) | LED 制御の正常・失敗・復帰を PC で試験する | 2A-1 [#2](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/2) | 共通 C で下表の3ケースを実行。fake の初期化と引数履歴を確認し、意図した失敗と復旧を XML・終了コードで確認 |
| 2B [#4](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/4) | 同じ LED 制御を GR-SAKURA で動かす | 2A-2 [#3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) | PC と同じ版の共通 C を CC-RX でビルド。テスト用ヘッダ・fake の混入がないことと、D2 の実機動作を記録 |
| 2C [#5](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/5) | 別の Windows PC で LED 試験を再現する | 2A-2 [#3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) | 別メンバーが手順書から初回とオフラインの両方を実行。比較結果と手順の修正を保存 |

2B と 2C は並行して進められる。実機や別 PC の準備待ちは該当する Issue に記録する。共通 C に修正が入ったら両方で同じ版を再確認する。4件が完了し、#1 の元のチェック項目と追加した実機・別 PC の結果を照合できたら #1 を閉じる。

A・B は #1 の完了条件に含めない。両方とも #2・#3 のホスト環境と #11 の CI を使い、#5 とは独立して進める。B-1 は #4 の LED サンプルを発展させ、B-6 は B-1 のタスクを再利用する。

## 例1の仕様と最初の試験

1回の点滅処理を `led_step(state)` に分ける。初期化時に実出力と状態を消灯にそろえる。次の論理値を `led_write(on)` に渡し、成功時だけ状態を更新する。失敗時はそのエラーを返し、次の呼出しで再試行する。実機では PA1 の極性と初期値を確認して実装する。出力失敗はホストで注入する仮想の条件で、GPIO 自体の故障検出は想定しない。

| 初期状態 | FFF が返す結果 | 期待する出力引数と判定 |
| --- | --- | --- |
| 消灯 | 成功、成功 | 2回の step で点灯、消灯の順。両方成功、最終状態は消灯 |
| 消灯 | 失敗 | 点灯要求1回、同じエラーを返し消灯状態を保持。その場で再試行しない |
| 消灯 | 失敗、成功 | 2回の step で点灯要求が2回。2回目だけ状態が点灯に変わる |

## A・B の試験計画

旧例1は上記の LED 試験。旧例2（2D）の PC と実機の確認は B-1 の同じ Issue に記録する。旧例3〜6の対応先は表の「旧例」欄に示す。追加分（—）も起票済み。数値は各例の試験仕様であり、製品に適用する際は前提を見直す。

### A　組込みソフトウェアで有用なホスト単体テスト

| 題材 | 旧例 | Windows での入力と判定 | GR-SAKURA での確認 |
| --- | --- | --- | --- |
| A-1 [#23](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/23) チャタリング | 3 | ON 2回では通知せず、連続3回で1回通知。長押し中は重複せず、OFF 3回で再受付 | 端子・極性・周期を確認し、短押し・長押し・再押下の通知数を比較 |
| A-2 [#24](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/24) 32ビットタイマ | 6 | 通常時と一周時を比較。開始 0xFFFFFFFE、期限差3なら 0 まで未到達、1 で一度だけ通知。再設定後も確認 | 同じ境界入力と実カウンタでの通常通知を確認 |
| A-3 [#25](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/25) 通信再試行 | 5 | 成功・回復不能なら即終了。一時失敗は合計3回まで送信し、最終エラーを返す。次の要求で回数をリセット | UART の条件を記録し、端末でデータと送信回数を照合 |
| A-4 [#26](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/26) 受信リングバッファ | 4 | 空読出しと容量4を確認。A〜D の後の E を拒否し、2件読んで E・F を加えると C〜F の順。空から再利用可能 | 既知の列で読出し順と満杯時の拒否件数を確認 |
| A-5 [#27](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/27) 設定の復旧 | — | B の消去・書込み・有効化の中断時は旧領域 A、完了後は B、両方破損なら初期値と異常通知 | RAM 上の中断時イメージで選択と通知を確認。実フラッシュの操作や電源遮断は対象外 |

### B　RX対応μT-Kernel 3.0 のシステムコールを FFF で偽装する

| 題材 | 旧例 | Windows での入力と判定 | GR-SAKURA での確認 |
| --- | --- | --- | --- |
| B-1 [#28](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/28) tk_slp_tsk・tk_wup_tsk | 2 | 待ちの成功・時間切れだけで LED を反転。起床要求の上限超過と対象なしを区別し再試行しない | CMT2 割込み、起床、D2 反転、再待ちを追跡 |
| B-2 [#29](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/29) tk_wai_sem・tk_sig_sem | — | 取得失敗なら通信・返却なし。取得後は通信失敗時も同じ ID に1回返却し、返却失敗も報告 | 先行タスクの返却後に後続タスクが同じ資源を取得 |
| B-3 [#30](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/30) tk_wai_flg・tk_set_flg | — | 送受信同時は各1回、異常を優先。時間切れでは古い値を無視。通知 ID・ビット・設定失敗を確認 | 待ち解除、ビットのクリアと次の待ちでの重複有無を確認 |
| B-4 [#31](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/31) tk_rcv_mbf | — | 戻り値の受信長を照合。未知・短いヘッダ・長さ不一致・時間切れでは実行せず、次の正常受信で復帰 | 最大長の領域を確保し、タスク間の転送長・順序・処理結果を照合 |
| B-5 [#32](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/32) tk_get_mpf・tk_rel_mpf | — | 取得失敗時は古いポインタを無視。処理失敗時も同じプールとアドレスに1回返却し、返却失敗時に二重返却しない | ブロック数を超えて取得・返却を繰り返し、空き数の回復を確認 |
| B-6 [#33](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/33) 無限ループ | — | 1回分の関数と2回目の待ちで longjmp する方法を比較。待ち2回・処理1回、複数回の停止とケース間の独立性を確認 | 本物の待ちで繰り返し動作を確認。map で試験用の脱出処理を除外できたことを確認 |

### 各例の共通成果物と完了条件

1. 機器依存処理を分離したテスト対象 C と公開ヘッダを保存し、同じ版を両環境で使う。
2. GoogleTest＋FFF で全観点を自動判定し、既存試験と CI も合格させる。
3. テスト仕様書・ケース一覧で目的、観点、ケース ID、初期条件、入力、期待値、判定根拠、テスト名を対応付ける。
4. ホスト手順と結果に親子の版、ツール版、コマンド、終了コード、CTest と XML の試験名・件数・合否を残す。
5. GR-SAKURA 手順と結果に CS+／CC-RX の DefaultBuild 構成、テスト用ヘッダ・fake の混入検査、操作、期待値、観測値、合否を残す。
6. 両環境の確認範囲、制約と再利用時の注意点を比較する。機材待ちは「PC 合格・実機未実施」のように分け、実機の合格に含めない。

親 Issue ごとに全例の成果物をそろえ、文書からソース・試験・結果へリンクする。

## ソースの分け方

| 配置案 | ビルド対象 |
| --- | --- |
| 子の `mtkernel_3/kernel/usermain/app/` | 共通の C と公開ヘッダ。PC と RX で同じパスのファイルを使用 |
| 子の `mtkernel_3/kernel/usermain/` | RX 専用の入出力、割込み、タスク本体。CS+ で明示登録 |
| 親の `tests/host/` | CMake、C++ テスト、FFF、必要になった OS 代替ヘッダ。PC 専用 |
| 親の `scripts/` と `artifacts/host/` | 構築・実行スクリプトと、管理外の依存キャッシュ、ビルド、結果 |

- PC は共通の .c を C コンパイラで個別にコンパイルし、C++ から公開ヘッダを `extern "C"` で参照する。fake も C リンケージに合わせる。ビルドログで言語と入力ファイルを確認する。
- FFF の `DEFINE_FFF_GLOBALS` は実行ファイルごとに1か所。各テストの SetUp で `RESET_FAKE`、`FFF_RESET_HISTORY()` とアプリ状態の初期化を行う。戻り値列、回数、引数履歴、必要な呼出し順を確認し、単独・順序変更でも合格させる。
- 2B では [基準版の確認手順](LED-DEBUG.md)に沿い、既存の待ちと CMT2 を維持し、直接反転する部分を置き換える。usermain は1つだけリンクする。CS+／CC-RX V3.08.00 の DefaultBuild で include 検索先・依存ヘッダ・map を調べ、共通 C と実出力が入り、テスト用ヘッダ、fake、GoogleTest が入らないことを確認する。
- [開発手順](WORKFLOW.md)に従い、基準タグ gr-sakura-led-v1 を保持する。公開時は子の変更を Fork に保存後、親に子の参照と対応するテストを記録する。実機書込みは対象と依頼を確認してから行う。

## B-1 の待ち・起床と μT-Kernel の契約

子 fd57318 の `mtkernel_3/` を基準にした。既存の `kernel/usermain/usermain_gr_sakura_sample.c` は79〜80行で待ちの戻り値にかかわらず D2 を反転し、86行で起床を要求する。以下のエラー処理は追加する例の仕様。

| 実ヘッダ・実装 | PC 側の照合内容 |
| --- | --- |
| `include/tk/syscall.h` 796〜797行 | `ER tk_slp_tsk(TMO tmout)` と `ER tk_wup_tsk(ID tskid)` の2つだけから始める |
| `include/tk/typedef.h`、`errno.h` | ER と ID は INT、TMO は W。TMO_POL は 0、TMO_FEVR は -1。エラーは対象構成の定義を参照 |
| `kernel/tkernel/task_sync.c` | 起床要求の有無と待ち解除、起床要求数の上限処理を確認。PC では戻り値のみを制御する |

タスクの1回分と割込みから呼ぶ起床要求処理を別々に試験する。待ち引数は既存の 500 を照合し、E_OK と E_TMOUT では各1回反転、それ以外では出力せず上位へエラーを返す。起床は対象 ID を1回渡し、E_QOVR でも割込み内で再試行しない。実機では正常経路とタスクの再待ちを確認する。

実装前に RX の型幅・符号、タイムアウト単位、設定マクロと宣言展開を対象版のヘッダ・時間管理実装で確認する。実ヘッダが PC で使えない場合だけ最小の代替宣言と対応表を作り、子の更新時に再照合する。ASP3 の値や Windows の long・ポインタ幅を流用しない。スケジューリング、割込み応答、時間精度は PC の合否から判断しない。

## チーム向け構築手順の整備

以下は LED 制御を含むチーム向け手順の計画。最小試験の実行方法は[冒頭の手順](#windows-の最小試験)を参照。

1. Windows で MinGW-w64（x86_64-w64-mingw32、GCC／G++ 11.5.0 を第一候補）、CMake／CTest 3.30.1、Ninja 1.12.1 を検証する。C と C++ の組、実行時 DLL、必要な C++ 規格を小さなビルドで確認する。配布元と入手可能な版を記録し、個人の PATH や e² studio の配置に依存させない。
2. 親を `git clone --recurse-submodules` で取得し、指定した親の版に合わせて `git submodule update --init --recursive` を実行する。親子の HEAD と差分を記録する。
3. 初回だけ `scripts/Setup-HostTests.ps1` でツールを診断し、[GoogleTest](https://github.com/google/googletest) と [FFF](https://github.com/meekrosoft/fff) の固定版を取得する。導入時に URL、タグとコミット、配布物の SHA-256、ライセンスと表記条件を記録し、照合後にキャッシュする。
4. 通常は `scripts/Test-Host.ps1` でローカル依存だけを使い、CMake 構成 → Ninja ビルド → CTest の順に実行する。キャッシュ不足時は不足名と初回手順を表示して停止する。ビルド先だけを新しくしてネットワークなしでも再実行する。
5. CTest に試験実行ファイル単位で登録し、実行ごとに新しい結果フォルダへ GoogleTest XML を別名で出す。テスト0件、XML 欠落、ビルド失敗、試験失敗を成功扱いせず、PowerShell まで非ゼロを伝える。失敗例の古い XML が次回の集計に混ざらないことも確認する。
6. 別 PC では開発者のビルド済みファイルをコピーせず、手順書だけで初回と再実行を行う。結果は次の単位で比較し、差があれば手順を修正してやり直す。基板のないメンバーも PC 試験に参加できる。

別 PC との比較は #5 で行う。ログ・XML・map・機器情報は親の artifacts/、採用結果は [STATUS.md](STATUS.md) に置く。

## 参考教材から取り入れる点

2022年度 第12回 TOPPERS コンテスト活用アイデア部門銀賞の[応募資料](https://www.toppers.jp/docs/contest/2022/I06_PST.pdf)、[教材](https://www.toppers.jp/docs/contest/2022/I06_slide.pdf)と[配布コード](https://www.toppers.jp/docs/contest/2022/I06_PST.zip)を参照した。

- 教材の `sample/RX63N/` と `unit_test/` の分離、FFF による下位関数の置換、ケースごとの初期化を採用する。教材の Makefile は g++ で7本の試験実行ファイルを作る。今回は CMake と CTest に手順を集約する。
- 教材の `unit_test/testTimerMain.cpp` は受信 fake から longjmp でループを抜ける。B-6 では setjmp と longjmp をホスト専用 C 内に閉じ、C++ の後処理を飛び越えないようにする。CTest のタイムアウトで停止失敗を検出する。
- 教材59〜60ページと `unit_test/build/result/main.py` の XML から CSV への集計は最終段階の参考にする。初回から XML は保存する。教材のソースや同梱ライブラリは転載しない。
