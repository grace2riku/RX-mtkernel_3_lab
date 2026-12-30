# GoogleTest＋FFF 導入計画

[全体計画](PLAN.md)の段階2を具体化する。[Issue #1](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/1) は最初の1例をチームで再現できるところまでを目安とする。[Windows の最小試験](#windows-の最小試験)と LED 制御の Windows 試験を確認済み。実機への組込みは #4 で扱う。

**最初の目標は、OS を知らない LED 制御の C 関数を Windows で試験し、その同じファイルで GR-SAKURA の D2 を点滅させること。** その後に μT-Kernel 3.0 の呼出しを加える。6例すべての完成や Python の導入を NT-Shell 着手の条件にはしない。

## Windows の最小試験

親の最小試験（#2）と子の LED 制御（#3）を一緒にビルドする。CS+ と基板は不要。公開後に別 PC で再現する場合は、#3 統合時の親を新しく取得し、親のルートで `git submodule update --init` を実行する。`git rev-parse HEAD` と `git submodule status` を記録し、子の SHA が `git ls-tree HEAD RX-mtkernel_3` と一致することを確認する。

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

通常は2行目だけを実行する。CMake が ZIP の SHA-256 を照合し、Ninja が Debug でビルドする。CTest の `host_smoke` と `host_led` が 2/2 合格し、`$LASTEXITCODE` が 0 なら成功。`ForwardTest.WritesValueOnce` が C++ から C の `forward_value(42)` を呼び、FFF の `write_value` が1回、引数 42 で呼ばれたことを確認する。FFF に同梱された旧版の gtest ヘッダを避けるため、FFF からは `fff.h` だけを取り出す。

### LED 試験の判定

`host_led` は子の `mtkernel_3/kernel/usermain/app/led.c` を C としてビルドする。各ケースは新しい消灯状態で始め、FFF の fake と履歴をリセットする。#4 でも同じ led.c と led.h を使い、実出力を消灯にそろえてから開始する。

| LedTest のケース | led_write の戻り値 | 要求順 | 各 step 後の状態 |
| --- | --- | --- | --- |
| TurnsOnThenOff | 0, 0 | 点灯、消灯 | 点灯、消灯 |
| KeepsOffOnError | -7 | 点灯 | 消灯 |
| RetriesOnNextStep | -5, 0 | 点灯、点灯 | 消灯、点灯 |

各 step の戻り値は led_write と同じ。表示された `artifacts/host/results/<GUID>/` の host_smoke.xml（1件）と host_led.xml（3件）で failures がともに 0 であることを確認する。実行ごとに別フォルダを使う。

失敗を再現するには `tests/host/led_test.cpp` の `EXPECT_EQ(-7, led_step(&state))` の期待値だけを -8 に変えて再実行する。終了コードが非ゼロで host_led.xml の KeepsOffOnError に failure があることを確認し、-7 に戻して再実行する。新しい XML で全4件合格を確認する。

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

[Host tests](../.github/workflows/windows-host.yml) は main 宛ての PR と main への push で動く。必須チェック候補はジョブ名 `Windows host tests`。ブランチ保護の設定は別途行う。

Windows Server 2022 の Windows PowerShell で、親に記録した子を取得し、[WinLibs の公開 SHA-256](https://github.com/brechtsanders/winlibs_mingw/releases/download/11.5.0posix-12.0.0-ucrt-r1/winlibs-x86_64-posix-seh-gcc-11.5.0-mingw-w64ucrt-12.0.0-r1.zip.sha256) から転記した固定値と配布 ZIP を照合して展開する。Setup-HostTests.ps1 で GoogleTest と FFF を取得・照合し、Test-Host.ps1 -BuildName ci で Debug ビルドと CTest、XML 検査を実行する。

PR の Checks から実行を開き、失敗時は最初に失敗したステップを確認する。試験後は成否にかかわらず Artifacts の `windows-host-results` に host_smoke.xml、host_led.xml と CTest の LastTest.log などを保存する。試験開始前に失敗してファイルがない場合はステップのログを参照する。

CI で失敗の伝播を確認するには、検証用ブランチだけで KeepsOffOnError の期待値を -7 から -8 に変更し、ジョブの失敗と XML の失敗 1 件を確認する。期待値を戻して同じチェックの成功を確認する。CC-RX ビルド、GR-SAKURA の D2 点滅、割込み・スケジューリング・時間精度は別途ターゲット環境で確認する。

## 進め方と判定

| 段階 | 作るもの | 次に進める条件 |
| --- | --- | --- |
| 2A　Windows だけで開始 | CMake、GoogleTest、FFF と例1。基板、CS+、OS ヘッダは不要 | 正常・異常系に合格。意図的に期待値を1つ変えて失敗、XML と終了コードを確認し、戻して再合格 |
| 2B　同じ C を RX で実行 | 例1の実機用 LED 出力関数。既存タスクから呼ぶ | CC-RX でリビルドし混入検査に合格。実機で関数の実行と D2 点滅を確認 |
| 2C　別 PC で再現 | 初回構築手順、再実行コマンド、依存の固定記録 | 別メンバーが新規クローンから例1を実行。オフラインでも同じテスト名・件数・合否を確認。ここで Issue #1 の全項目を照合 |
| 2D　OS 境界を追加 | 例2の待ちと起床を個別に fake 化 | PC でエラー分岐を検証し、実機で本物のサービスコール経由の動作を確認。ここまでを全体計画の段階2とする |
| 拡張　題材を増やす | 例3〜6を1つずつ追加 | 例ごとに PC、RX、別 PC の記録をそろえる。NT-Shell とは独立に進める |
| 最終　結果の集計 | 必要に応じ Python で XML を CSV に変換 | 成功・失敗・スキップの件数を原本と照合。欠落・壊れた XML を検出し、集計で試験失敗を上書きしない |

## Issue の分担

例1の導入は #1 のチェックリストで追跡する。各作業の Issue からも #1 を参照できる。

| 段階 | 作業名 | 前提 | この作業を閉じる条件 |
| --- | --- | --- | --- |
| 2A-1 [#2](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/2) | Windows で GoogleTest と FFF のビルドを確認する | なし | ツール・依存版、取得元、ライセンス、配置を確定。最小の C 関数と C++ テストで fake を1回呼び、CTest で成功。初回取得とオフライン再ビルドの手順を残す |
| 2A-2 [#3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) | LED 制御の正常・失敗・復帰を PC で試験する | 2A-1 [#2](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/2) | 共通 C で下表の3ケースを実行。fake の初期化と引数履歴を確認し、意図した失敗と復旧を XML・終了コードで確認 |
| 2B [#4](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/4) | 同じ LED 制御を GR-SAKURA で動かす | 2A-2 [#3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) | PC と同じ版の共通 C を CC-RX でビルド。テスト用ヘッダ・fake の混入がないことと、D2 の実機動作を記録 |
| 2C [#5](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/5) | 別の Windows PC で LED 試験を再現する | 2A-2 [#3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) | 別メンバーが手順書から初回とオフラインの両方を実行。比較結果と手順の修正を保存 |

2B と 2C は並行して進められる。実機や別 PC の準備待ちは該当する Issue に記録する。共通 C に修正が入ったら両方で同じ版を再確認する。4件が完了し、#1 の元のチェック項目と追加した実機・別 PC の結果を照合できたら #1 を閉じる。

**後続の作業は #1 の完了条件に含めない。**

- 2D は「待ち・起床の宣言を照合して PC でエラー分岐を試験する」と「本物のサービスコールで起床から再待ちまで確認する」の2件に分ける。両方の完了で全体計画の段階2を閉じる。
- 例3〜6は着手時に各1件を起票し、PC・RX・別 PC の結果を同じ Issue にまとめる。Python 集計は XML の形式が固まった時点で独立した1件とする。

## 例1の仕様と最初の試験

1回の点滅処理を `led_step(state)` に分ける。初期化時に実出力と状態を消灯にそろえる。次の論理値を `led_write(on)` に渡し、成功時だけ状態を更新する。失敗時はそのエラーを返し、次の呼出しで再試行する。実機では PA1 の極性と初期値を確認して実装する。出力失敗はホストで注入する仮想の条件で、GPIO 自体の故障検出は想定しない。

| 初期状態 | FFF が返す結果 | 期待する出力引数と判定 |
| --- | --- | --- |
| 消灯 | 成功、成功 | 2回の step で点灯、消灯の順。両方成功、最終状態は消灯 |
| 消灯 | 失敗 | 点灯要求1回、同じエラーを返し消灯状態を保持。その場で再試行しない |
| 消灯 | 失敗、成功 | 2回の step で点灯要求が2回。2回目だけ状態が点灯に変わる |

### サンプル全6例の候補

例1と2を先に実施し、例3〜6は機材の準備に応じて順序を変えられる。境界値や回数は教材用の仮仕様。

| 例と題材 | PC で与える条件と期待値 | GR-SAKURA での観察点 |
| --- | --- | --- |
| 1　LED 出力 | 上表の成功・失敗・復帰 | D2 と論理状態が交互に変わる |
| 2　タスク待ちと起床 | 待ちの成功・時間切れ・その他エラー、起床要求の上限超過を個別に注入 | CMT2 割込みから実タスクの再待ちまでを追う |
| 3　スイッチのチャタリング | 2回一致後の反転では通知なし。3回連続一致で押下を1回通知。長押しで重複なし | 基板の入力端子を確認し、実際の押下・解放と通知数を比較 |
| 4　受信リングバッファ | 容量 N まで格納し、N+1 件目を拒否。読出し後に追加し、末尾をまたいでも先入れ先出し | RX 上で既知のバイト列を投入し、読出し順と件数を確認 |
| 5　通信の再試行 | 送信が一時失敗2回後に成功、または3回連続失敗。どちらも4回目なし、最終結果を区別 | UART 接続確認後、実送信の内容と回数を端末で照合 |
| 6　タイマの桁あふれ | 32ビット符号なしカウンタで開始 0xFFFFFFFE、期限差3。現在値0で未満、1で一度だけ期限到達 | RX 上で同じ境界値を渡し、通常のカウンタでも期限通知を確認 |

例4・6は実機でも固定入力を使える。実 UART の受信性能やタイマ精度は別の測定項目とする。機材待ちの例は「PC 合格・実機未実施」と記録し、完了にしない。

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

## 2D で初めて扱う μT-Kernel の契約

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

記録は例ごとに親子の版、ツール・依存版、入力、期待値、PC の件数と合否、別 PC の結果、RX のビルド条件・観測値、未実施事項を残す。ログ・XML・map・機器情報は親の artifacts/、採用結果は [STATUS.md](STATUS.md) に置く。

## 参考教材から取り入れる点

2022年度 第12回 TOPPERS コンテスト活用アイデア部門銀賞の[応募資料](https://www.toppers.jp/docs/contest/2022/I06_PST.pdf)、[教材](https://www.toppers.jp/docs/contest/2022/I06_slide.pdf)と[配布コード](https://www.toppers.jp/docs/contest/2022/I06_PST.zip)を参照した。

- 教材の `sample/RX63N/` と `unit_test/` の分離、FFF による下位関数の置換、ケースごとの初期化を採用する。教材の Makefile は g++ で7本の試験実行ファイルを作る。今回は CMake と CTest に手順を集約する。
- `unit_test/testTimerMain.cpp` は C ソースを直接取り込み、受信 fake から longjmp でループを抜ける。今回は公開関数を1回ずつ呼び、内部変数への依存や C++ の後処理を飛び越す問題を避ける。
- 教材59〜60ページと `unit_test/build/result/main.py` の XML から CSV への集計は最終段階の参考にする。初回から XML は保存する。教材のソースや同梱ライブラリは転載しない。
