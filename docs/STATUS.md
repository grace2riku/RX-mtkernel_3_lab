# 作業状況

更新日：2026-12-31

## [テストの目的とコメントの書き分け](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/40)（2026-12-31、ローカル確認済み）

親 `docs/issue-40-test-intent` の基準は c333e0fec67a545a3588cce2a5dbab985335daca。子は 3ac7535be98d93e302456bd3be69d2aca57fb207 のまま。[AGENTS.md](../AGENTS.md) に How・What・Why・Why not の指針を追加した。

- [LedTest.KeepsOffOnError](../tests/host/led_test.cpp) で、点灯要求（引数 1）が 1 回、書き込み結果が -7 のときに `led_step` が -7 を返し、`state.on` が 0 のままという検証内容と命名例を照合した。
- macOS、Apple Clang 15.0.0、CMake 4.3.4、Ninja 1.13.2、Debug で `./scripts/test-host.sh` は終了 0。CTest 2/2、GoogleTest 4 件（WritesValueOnce、TurnsOnThenOff、KeepsOffOnError、RetriesOnNextStep）が合格。差分検査も合格。
- PowerShell がないため環境診断は Git と各ツールで代替。Windows、CC-RX、実機確認は未実施。

## [学習ノート](LEARNING-NOTES.md) [#38](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/38)（2026-12-31、ローカル確認済み）

親 docs/issue-38-learning-notes の基準は 4e93f7c04f9984e837dc8d58585707e5f1c22b41。子は 3ac7535be98d93e302456bd3be69d2aca57fb207 のまま。README に入口を追加した。

- #23 の親 0da9d44、子 973a1dd を artifacts に取り出し、A1-01〜03 の入力・確定状態・通知累計を全27周期で照合。macOS 13.7.8、Apple Clang 15.0.0（C11／C++17）で同じ button.c に説明用 ButtonExample 1件と元の ButtonTest 3件を別々にリンクし、全件合格、各終了 0。
- 現行ブランチの ./scripts/test-host.sh は Debug、CMake／CTest 4.3.4、Ninja 1.13.2 で終了 0。CTest 2/2、XML で host_smoke 1件と host_led 3件が合格。
- markdown-it-py 4.0.0 で README と本文を HTML に変換し、入口、文書内リンク8本、表5個、ひな形の追記を確認。固定リンク先は Git の各版と照合。差分検査合格。
- 完了処理で説明用1件、#23 の3件、現行の4件を再実行し、全件合格。GitHub 上の表示と CI の結果は PR と #38 に記録する。
- PowerShell がなく診断は Git とツールで代替。手元での Windows、CC-RX、実機確認は未実施。#23 の実機確認は引き続き同 Issue で扱う。

## macOS のホスト試験 [#36](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/36)（2026-12-31、ローカル確認済み）

親 feature/issue-36-macos-host-tests の基準は bfe9bcad3cdc0faada7578f880b97301cb79eb9f。子は 3ac7535be98d93e302456bd3be69d2aca57fb207 を初期化し、変更なし。[Mac の手順](HOST-TESTS.md#macos-のホスト試験)と CI を追加した。

- macOS 13.7.8（Intel x86_64）、Apple Clang 15.0.0、Python 3.12.8、CMake／CTest 4.3.4、Ninja 1.13.2、Debug。setup-host-tests.sh で両 ZIP の SHA-256 が一致。test-host.sh の初回と再実行は両方とも終了 0、CTest 2/2 合格。
- 各回の XML で ForwardTest.WritesValueOnce、LedTest.TurnsOnThenOff、LedTest.KeepsOffOnError、LedTest.RetriesOnNextStep の全4件が合格。#34 の Windows 記録と一致した。
- 一時コピーで FFF の ZIP 欠落と破損は各終了 1、期待値を 42 から 43 に変えると WritesValueOnce が失敗して終了 8、GTEST_FILTER で全件除外すると終了 1 を確認。
- 利用者のターミナルでも CTest 2/2、保存した XML 2本で全4件合格を確認。完了処理の再実行も全4件合格、終了 0。
- PowerShell がなく環境診断の ps1 は未実施。Git と各ツールで直接確認した。Windows と macOS の CI 結果は PR と #36 に記録する。手元での Apple Silicon、Windows、CC-RX、実機確認は未実施。#5 は継続。

## NT-Shell 前のホスト試験計画 [#34](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/34)（2026-12-31、文書整備）

親 docs/issue-34-host-test-plan の基準は fa2f9f9088ffb20c59bcf17e2e60c25ffd62b7b3、子は 3ac7535be98d93e302456bd3be69d2aca57fb207。子の変更なし。

- [実験計画](PLAN.md)、[ホスト試験計画](HOST-TESTS.md)、AGENTS.md、README.md の推奨順を照合した。最小環境の次は A の5例、B の6例、NT-Shell、性能調査、RX630 移植。既存 LED の Windows・実機確認と、未完了の別 PC 再現 #5 を分けた。
- 旧「2D」「例3〜6」と「NT-Shell」を検索し、旧例は対応表に整理した。親 #21・#22 と個別 #23〜#33 のリンク先で題材・観点・完了条件を照合。相対リンクのファイル存在確認と git diff --check は合格。
- Windows PowerShell 5.1、WinLibs GCC／G++ 11.5.0、CMake／CTest 3.30.1、Ninja 1.12.1、Debug。Test-Host.ps1 -BuildName issue34 は終了 0。CTest は host_smoke・host_led の 2/2 合格。XML で ForwardTest.WritesValueOnce、LedTest.TurnsOnThenOff、LedTest.KeepsOffOnError、LedTest.RetriesOnNextStep の全4件を確認した。
- 完了処理で同じ条件の Test-Host.ps1 -BuildName issue34finish を実行。CTest 2/2、上記4件が合格し、終了コードは 0。
- 今回は親の文書のみ。新規11例の実装・試験、別 PC 再現、CC-RX ビルド、実機操作は未実施。CI は PR で確認する。

## main の保護 #12（2026-12-30、有効化）

[Issue #12](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/12) の前提 #11 は完了。親 chore/issue-12-main-ruleset の基準は b9a710ac7b15e270c68d70edfd0451b465b83207、子は 3ac7535be98d93e302456bd3be69d2aca57fb207。子の変更なし。

- 公開リポジトリで管理権限を確認。適用前の main は protected=false、Rulesets は 0 件。[基準版の Windows host tests](https://github.com/grace2riku/RX-mtkernel_3_lab/actions/runs/52763614780/job/163310336952) は成功。[単独開発向けの設定・検証・復旧手順](MAIN-RULESET.md)を作成した。
- Windows PowerShell 5.1、WinLibs GCC／G++ 11.5.0、CMake／CTest 3.30.1、Ninja 1.12.1、Debug。Test-Host.ps1 -BuildName issue12 は終了 0、CTest 2/2。host_smoke の ForwardTest.WritesValueOnce と host_led の LedTest.TurnsOnThenOff、KeepsOffOnError、RetriesOnNextStep が合格。
- 完了処理で手順書に LED の具体例を追加し、同じ条件で -BuildName issue12finish を実行。全 4 件合格、終了 0。CC-RX ビルド・実機試験は未実施。
- 利用者の依頼で親 main のみに [main-pr-host-tests](https://github.com/grace2riku/RX-mtkernel_3_lab/rules/30898957) を適用。例外なし、PR 必須、承認 0 件、最新化と GitHub Actions の Windows host tests 必須、削除と強制 push 禁止。適用ルールを API で再取得し、[PR #20](https://github.com/grace2riku/RX-mtkernel_3_lab/pull/20) の 13d5575 が成功・マージ可能（clean）であることを確認。
- a02574da2ebaeaa10db3382503e647ee55a2f58b で期待値だけを -8 に変更。ローカル終了 8、[Actions 失敗](https://github.com/grace2riku/RX-mtkernel_3_lab/actions/runs/52769633260)（ステップ終了 1）。いずれも LedTest.KeepsOffOnError だけが失敗。PR の mergeable_state は実行中・失敗後とも blocked。失敗版でマージ操作は行っていない。
- f36009cb98b80d30bab8268a3ae98eda2fcabf0f で期待値を -7 に復元。13d5575 と差分なし。ローカル全 4 件合格、終了 0。[Actions 成功](https://github.com/grace2riku/RX-mtkernel_3_lab/actions/runs/52769852794) 後に blocked から clean に戻り、追加承認なしでマージ可能になった。

## LED 単体テストの別 PC 再現 #5（2026-12-30、同一 PC の別ディレクトリで合格）

[Issue #5](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/5) の前提 #3 は完了済み。親 docs/issue-5-led-reproduction で[再現手順と比較基準](LED-REPRODUCTION.md)を作成した。

- この PC で親を新規クローンし、親 a800d8fbc0252f790d4ace3c54b6cb7d0781f6fb、子 3ac7535be98d93e302456bd3be69d2aca57fb207 を使用。Windows PowerShell 5.1.26100.10248、Git 2.52.0.windows.1、WinLibs GCC／G++ 11.5.0（x86_64-w64-mingw32）、CMake／CTest 3.30.1、Ninja 1.12.1、Debug。
- Setup-HostTests.ps1 で依存 ZIP 2件を初回取得・照合し終了コード 0。Test-Host.ps1 の first と、Setup を再実行せず別のビルド先を使った cached はともに終了コード 0。CTest は host_smoke と host_led の 2/2 合格。XML は最小試験 1 件、LED 3 件が全件合格し、両回の名前・件数・合否が一致した。
- 別 PC で枠ごとにコピーできるように再現手順を5つに分割した。Windows PowerShell 5.1 で全枠を構文確認し、この PC で版の照合、ツール確認、XML 表示、新しいビルド先を使う手順 5 を確認した。ネットワーク接続中に CTest 2/2 合格、終了コード 0。

- 利用者の実行ログを照合した。この PC の別ディレクトリに新規クローンし、上記と同じ親子の版・ツール版で依存を初回取得。初回とキャッシュを使った新規ビルドはともに終了コード 0、CTest 2/2 合格。各回の別々の XML で全4件が run / completed、failures・errors・disabled はすべて 0。基準と名前・件数・合否が一致した。この2回はネットワーク接続中に実行した。
- その後、利用者が同じ PC でネットワークを切断して手順 5 を再実行。依存キャッシュを使い、新しいビルド先で Ninja 全10工程が完了。終了コード 0、CTest 2/2 合格（0.36 秒）。今回の XML で host_smoke 1 件と host_led 3 件がすべて run / completed、failures・errors・disabled はすべて 0。オンライン初回とテスト名・件数・合否が一致した。
- 利用者の報告では別 PC はウイルス対策ソフトの影響で実行を完了できなかった。別 Windows PC での初回実行、ネットワーク切断後の新規ビルド、両 PC の結果比較が残る。

## GR-SAKURA への LED 制御の組込み #4（2026-12-30、実機試験合格）

[Issue #4](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/4)。前提 #3 は親 b441939 で統合済み。親 feature/issue-4-gr-sakura-led（基準 aeaf7c5）、子 lab/gr-sakura（[3ac7535](https://github.com/grace2riku/RX-mtkernel_3/commit/3ac7535be98d93e302456bd3be69d2aca57fb207)）。基準タグ gr-sakura-led-v1 の子 fd57318 のタスクと CMT2 を維持。#3（子 a0ada77）で追加した kernel/usermain/app/led.c と led.h は変更していない。

- GR_SAKURA.mtpj の対象外だった汎用 usermain.c の登録を app/led.c に置き換え、SourceItem43 のビルドを有効化。初回は無効のままで E0562310（_led_step 未定義）。CS+ の終了コードは失敗時も 0 だったため、ログ末尾と最終 map を照合した。
- [ルネサスの GPIO 解説](https://www.renesas.com/ja/support/engineer-school/mcu-programming-peripherals-01-gpio)（D1 の HIGH 点灯・LOW 消灯と LED 番号の切替）と既存サンプルの D2 配線に基づき、PA1 を High で点灯とした。タスク起動前に led_write(0) で PODR.B1 を Low にしてから PDR.B1 を出力に設定。tsk_a は消灯状態で開始し、従来の CMT2 と tk_slp_tsk(500) を保って起床ごとに led_step を呼ぶ。led_write はレジスタ書込み後に 0 を返し、物理的な故障は検出しない。
- artifacts/issue4/verified/ の新規コピーで CS+ V8.16.00 /bb DefaultBuild、CC-RX V3.08.00、RXv1、C99、_GR_SAKURA_。成功 1、失敗 0、エラー 0、警告 4（すべて W0561016、評価版残り 58 日）。プロジェクト、サンプル、共通 C とヘッダの SHA-256 は作業ツリーと一致。
- 品質記録の include は config、include、kernel/knlinc、include/sys/sysdepend/cpu/r5f563n。1st の C コンパイル条件で出力を -output=dep に替えた 46 件を調査。共通 C とサンプルが同じ app/led.h を参照し、サンプルは r5f563n の iodefine.h を使用。最終 DefaultBuild/GR_SAKURA.map で led.obj の _led_step、usermain_gr_sakura_sample.obj の _led_write と _usermain を確認。汎用 usermain.obj、ホスト試験用パス、FFF、fake、GoogleTest の混入なし。
- Windows PowerShell 5.1、WinLibs GCC/G++ 11.5.0、CMake/CTest 3.30.1、Ninja 1.12.1、Debug。Test-Host.ps1 -BuildName issue4 は終了 0、CTest 2/2。ForwardTest.WritesValueOnce と LedTest の TurnsOnThenOff、KeepsOffOnError、RetriesOnNextStep が合格。
- ユーザーが GR-SAKURA（RX63N）で実機試験 5 項目の合格を確認。ダウンロードは正常終了し、F5 実行で D2 が連続点滅。led_step 内のブレークポイントで停止し、state->on が 0 と 1 で交互に変化した。ブレークポイント解除後も再実行で点滅を継続。点滅周期の実測値は未記録。
- 作業プロジェクトと検証用コピーの DefaultBuild/GR_SAKURA.mot の SHA-256 は一致（D965AD78DD497565AAA21F4D64A3F0D45915D99BC33FD7B060738F226DEE9CA5）。

## Windows ホスト試験の CI #11（2026-12-30）

[Issue #11](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/11)・[PR #17](https://github.com/grace2riku/RX-mtkernel_3_lab/pull/17)。親 chore/issue-11-windows-host-ci（基準 b441939）、子 a0ada77。前提 #10 は完了済み。[実行条件・必須チェック候補・実機の範囲](HOST-TESTS.md#github-actions-での確認)を記録。

- PyYAML 6.0.3 で YAML を読み込み、イベントとジョブ名を確認。WinLibs ZIP の SHA-256 は公開値と一致。Windows PowerShell 5.1、GCC／G++ 11.5.0、CMake／CTest 3.30.1、Ninja 1.12.1、Debug で確認。
- ローカルで Test-Host.ps1 -BuildName issue11 を実行。GTEST_FILTER=ForwardTest.* で LED 0 件を検出し終了 1。解除後は ForwardTest.WritesValueOnce と LedTest の TurnsOnThenOff、KeepsOffOnError、RetriesOnNextStep が合格（CTest 2/2、終了 0）。
- 隔離コピーで Setup-HostTests.ps1 による依存 ZIP 2 件の再取得・照合後、-BuildName ci で KeepsOffOnError の期待値を -8 に変更して XML 失敗 1 件、終了 8 を確認。復元後は XML 2 ファイル計 4 件合格、終了 0。
- GitHub Actions の Windows host tests は [740a9d2](https://github.com/grace2riku/RX-mtkernel_3_lab/actions/runs/52713825837) で 4 件合格。[70371f0](https://github.com/grace2riku/RX-mtkernel_3_lab/actions/runs/52713909556) で期待値を -8 にすると KeepsOffOnError だけが失敗し、ジョブも失敗（ステップ終了 1）。両方で windows-host-results の保存に成功。期待値を -7 に復元し、ローカルで再度 4 件合格。CC-RX ビルド、実機確認は未実施。

## LED 制御の Windows 試験 #3（2026-12-30）

[Issue #3](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/3) 。親 feature/issue-3-led-host-tests（基準 25807b2）で、子 lab/gr-sakura の [a0ada77](https://github.com/grace2riku/RX-mtkernel_3/commit/a0ada7742e36bd84064395ac19ec14bfaf6d795c) を参照。#4・#5 では #3 の完了コメントに記録する親のマージ SHA と、この子の版を使用する。

- [実行手順と期待値](HOST-TESTS.md#led-試験の判定)の固定依存と WinLibs GCC／G++ 11.5.0、CMake／CTest 3.30.1、Ninja 1.12.1、Debug、Windows PowerShell 5.1、Test-Host.ps1 -BuildName issue3。既存 ZIP から新規ビルドし、led.c は GCC、led_test.cpp は G++ でコンパイル。
- KeepsOffOnError の期待値を -8 に変え、host_led.xml に失敗1件、終了コード 8。GTEST_FILTER=ForwardTest.* で LED 0件、CTest で host_led の GTEST_OUTPUT を空にして XML 欠落を作り、各終了コード 1。復元後は別フォルダで XML 2件を確認。ForwardTest.WritesValueOnce と LedTest の TurnsOnThenOff、KeepsOffOnError、RetriesOnNextStep が合格（CTest 2/2、終了コード 0）。
- CC-RX ビルド、実機、別 PC での再現は未実施。

## 開発手順 #10（2026-12-30）

[GitHub の Issue・Pull Request テンプレートを整備する](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/10)。機能・不具合・文書の Issue フォーム、PR テンプレート、API 記入手順を追加。 PyYAML 6.0.3 で構文、重複キー、ID、必須欄を検査し、PR 項目と文書リンクを確認。GitHub 作成画面の表示は未確認。 Windows の既存 WinLibs・Debug で Test-Host.ps1 は CTest 1/1 合格。子 fd57318 に変更なし。

## 開発手順 #9（2026-12-30）

[Codex Skills で Issue の開始・完了・状況確認を定型化する](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/9)。開始・完了・状況確認の Skill と読み取り専用の親子診断を追加。 Python 3.12.14、PyYAML 6.0.3 で quick_validate 3件とリンクを確認。PowerShell 5.1 で HEAD・子の版と実行前後の差分を照合。新規セッションでの自動選択は未確認。 Windows の既存 WinLibs・Debug で Test-Host.ps1 は CTest 1/1 合格。子 fd57318 に変更なし。

## 開発手順 #8（2026-12-30）

[標準開発フローの策定](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/8)。[標準開発手順](DEVELOPMENT-FLOW.md)と AGENTS.md に依頼の範囲、親子の保存順、PR、再開と完了の判定を記載。 文書リンクと差分を検査。 Windows の既存 WinLibs・Debug で Test-Host.ps1 は CTest 1/1 合格。子 fd57318 に変更なし。

## ホスト試験の main 統合前確認（2026-12-30）

[PR #7](https://github.com/grace2riku/RX-mtkernel_3_lab/pull/7) で #2 の最小試験と #6 の手順書をまとめて扱う。親 main f6d8530 から作業ブランチ f592a36 までの3コミットを照合し、差分検査に合格。下記の WinLibs と Debug 設定で Test-Host.ps1 を再実行し、ForwardTest.WritesValueOnce は CTest 1/1 合格。子 lab/gr-sakura fd57318 に変更なし。

## 最小試験の変更手順（2026-12-30）

親 feature/issue-2-host-test-setup の 3352349 で VS Code の cmake.sourceDirectory を `${workspaceFolder}/tests/host` に変更し、プッシュした。JSON を解析し、親を起点に CMakeLists.txt を参照できることを確認。VS Code 画面での動作確認は未実施。子 lab/gr-sakura fd57318 は変更なし。

[テスト開発手順書](HOST-TESTS-GUIDE.md)を作成し、検証後に[Issue #6](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/6)を起票。前回と同じ WinLibs、依存 ZIP、Debug 設定で artifacts/practice/ のコピーを使用した。既存ファイルへの 0 のケース追加・削除、別ファイルでの負数の検証・削除、C ファイルの追加・削除で GoogleTest は各回 1→2→1 件、CTest は毎回 1/1 合格。負数だけの選択実行と fake 定義の移動も合格。コピーの復元時に設定の書き戻しに失敗したため、元の CMakeLists.txt を再コピー。再ビルドと一覧表示で ForwardTest.WritesValueOnce の1件に戻ったことを確認した。ログは同フォルダの *.log。Issue #3〜#5 は未着手。

## Windows の最小試験（2026-12-29）

[Issue #2](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/2) の4条件をこの PC で確認。親 f6d8530 から feature/issue-2-host-test-setup を作成し、親の scripts/、tests/host/ の作業差分で実行。子 lab/gr-sakura fd57318 は変更なし。[構築手順・固定コミット・SHA-256・ライセンス](HOST-TESTS.md#windows-の最小試験)を記録した。

- 環境診断では PATH 上にホスト C++ がなく、COM は代替照会で0件。Windows PowerShell 5.1 で WinLibs の bin を一時指定。MinGW-w64 12.0.0、GCC／G++ 11.5.0（x86_64-w64-mingw32）、CMake／CTest 3.30.1、Ninja 1.12.1、GoogleTest v1.15.2、FFF v1.1 を採用。
- 初回取得は Windows の証明書検証を使う Invoke-WebRequest で成功。キャッシュなしの通常実行は取得手順を表示して終了コード 1。FFF 同梱の旧 gtest との競合は fff.h だけを検索対象にして解消。Debug で forward.c は gcc -std=gnu11、forward_test.cpp は g++ -std=gnu++17。nm で両関数の C シンボル、objdump で DLL を確認。
- CTest の host_smoke（ForwardTest.WritesValueOnce）は引数 42、呼出し1回で 1/1 合格。別フォルダに tests/host/、Test-Host.ps1 とキャッシュの ZIP 2件のみをコピーし、オフラインで新規ビルドして同じ 1/1 合格。ともに終了コード 0。ログは artifacts/host/build.log と artifacts/check2/offline.log。
- #3 以降の LED 制御、XML と意図的な試験失敗の確認、RX ビルド、実機、別 PC での再現は未実施。

## PC 単体テストの方針（2026-12-29）

[Issue #1](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/1) （未完了、コメント0件）、TOPPERS の応募資料・教材・配布コード、子の待ち・起床 API と LED 実装を確認し、[段階別計画と6例](HOST-TESTS.md)を作成。親 main 336b99c、子 lab/gr-sakura fd57318。環境診断で CS+、CC-RX、CMake、CTest、Ninja を検出。PATH 上のホスト C++ 候補は未検出。COM は代替照会で0件。以前確認した PATH 外の MinGW-w64（G++ 11.5.0、x86_64-w64-mingw32）、CMake／CTest 3.30.1、Ninja 1.12.1 を第一候補とする。[Issue の分担](HOST-TESTS.md#issue-の分担)に沿って #1 を更新し、#2〜#5 を起票。チェックリストと相互参照で管理し、5件の本文と未完了状態を確認した。次は [#2 Windows ビルド確認](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/2)。ツール・依存版の確定、ライブラリ導入、テスト作成・実行、別 PC 再現、新規例の RX ビルド・実機確認は未実施。

## LED サンプルの実機デバッグ

親 b514d5c（gr-sakura-led-v1）、子 fd57318。CS+ と E2 Lite で CMT2 起床要求の86行目、LED 反転の80行目、次の待ちの79行目の順に停止を確認。追加したハードウェアブレークを解除し F5 で再開。「実行中」「Sleep」を確認。[起動経路と再現手順](LED-DEBUG.md) に記録。周期測定、リセット試験、UART 試験は未実施。

## GR-SAKURA 実機での初回実行

親の基準タグ `gr-sakura-led-v1` は、子の [fd57318](https://github.com/grace2riku/RX-mtkernel_3/commit/fd5731873373cbb1f4bfdd2f023bbe715eca1f43) を参照。試験時のプロジェクトと同一のファイルを保存し、CS+ 生成物を除外した。C ソースは上流 02fb675 のまま。

標準版 GR-SAKURA（R5F563NBDDFP）、RX E2 Lite、JTAG 6 MHz、給電設定 3.3 V、ICLK 設定 96 MHz。子 02fb675 の CS+ 設定変更後に CC-RX V3.08.00 でリビルドした DefaultBuild/GR_SAKURA.abs を使用。保存した成果物との一致を確認し、ユーザーの上書き承認後に CS+ で「デバッグ・ツールへダウンロード」を実行。usermain_gr_sakura_sample.c の usermain 先頭（28行目、0xFFF021EC）で BREAK を確認。F5 相当の実行操作後に「実行中」と「Sleep」を確認。ユーザーが基板上の LED D2（PA1）の点滅を目視確認。既存サンプルの LED 動作試験は合格。周期測定、割込み・タスクの個別確認、リセット試験、UART 試験は未実施。

## CS+ でのリビルド（2026-12-28 23:21）

ユーザーが子 02fb675 の設定変更後に DefaultBuild をリビルド。成功 1、失敗 0、エラー 0。品質記録で警告 4 件すべてが評価版通知 W0561016 と確認。初回と最終 .mot がバイト単位で一致し、最終 .map の差は日時のみ。この時点では書込み前。

## E1 と E2 Lite の確認（2026-12-28）

ユーザー申告では別の Windows 11 PC で約2日前に E1 が動作。この PC は E1 のドライバー読み込みエラーが継続。両 PC の設定差は未特定。ユーザー申告の機種は E2 Lite。E2 Lite 用に WinUSB ドライバー 3.0.0.0 が登録済みであることを pnputil と INF で確認。USB 接続後に Windows で E2 Lite を検出。状態 OK、問題コード 0、使用中のサービス WINUSB、ドライバー 3.0.0.0。CS+ で子リポジトリの GR_SAKURA.mtpj が開いており、デバッグ・ツールの表示は RX E1(JTAG) と確認。その後、ユーザーの画面で RX E2 Lite への切替と非接続状態を確認。JTAG 6 MHz、EXTAL 12 MHz、給電設定あり（3.3 V）。ユーザーの保存後、子の GR_SAKURA.mtpj の R5F563NBDxFP 用設定で動作周波数 100 → 96 MHz、JTAG 16.5 → 6 MHz、給電あり 3.3 V、CC-RX V3.08.00 を確認。ユーザー確認では標準版 GR-SAKURA 単体で拡張基板・外付け回路なし。基板側の USB と外部電源は取り外し済み。ユーザーが E2 Lite の14ピン接続完了と実刻印 R5F563NBDDFP を確認。CS+ の R5F563NBDxFP と一致。配線後の Windows で E2 Lite は OK。基板の消費電流は未測定。接続後の結果は初回実行の項を参照。Windows の保護設定は変更していない。

## GR-SAKURA 初回ビルド（2026-12-28）

親 d660b88、子 02fb675（lab/gr-sakura）の複製で CS+ V8.16.00／CC-RX V3.08.00、DefaultBuild 成功。エラー 0 件、評価版警告 W0561016 が 5 件。最終マップで D2 点滅サンプルのリンクを確認。[条件と実機での観察点](GR-SAKURA.md)を参照。通常ユーザーの Windows で確認時に E1 に該当するデバイスと COM ポートは検出されず。ユーザーより E1 の14ピン接続、E1 給電、別 PC で動作したジャンパ設定の維持を確認。その後 USB 接続で E1 を検出。Windows 11 Pro で E1usb.sys の読み込みがブロックされ、コード 39（Code Integrity イベント 3077）。CS+ 接続は保留。ドライバーと Windows の保護設定は変更していない。書込み、実機動作、UART 試験は未実施。

## 開発手順の見直し（2026-12-28）

親 dece5af、子 02fb675、Git 2.52.0.windows.1 で作業場所と接続先を確認。[日々の開発手順](WORKFLOW.md)と[Git コマンド集](GIT-COMMANDS.md)を分離。作業場所、保存順、上流の更新を SVG 図で示した。GR_SAKURA.mtpj に両方の usermain ソースが登録されていることを確認。ビルド対象の確定、ビルド、実機確認、フォーク元からの更新取り込みは未実施。

## Windows の Git 所有者確認（2026-12-28）

Git 2.52.0.windows.1 で親 9496ad0 と子 02fb675 の状態を確認。通常ユーザーと Codex の所有者の違いにより、通常ユーザーで親子の status と submodule status が dubious ownership で停止。両リポジトリのパスを各コマンド内だけ -c safe.directory で指定すると3件とも成功し、子は V1.00.10g と一致。ユーザー承認後、通常ユーザーの Git 設定で親と子の2パスだけを safe.directory に永続登録。所有者・アクセス権は変更せず、通常ユーザーで git status -sb、git -C RX-mtkernel_3 status -sb、git submodule status が一時指定なしで成功。ビルド、実機操作は未実施。

## Fork と submodule（2026-12-27）

GitHub CLI 2.86.0 で yuji-katori/RX-mtkernel_3 から公開 Fork grace2riku/RX-mtkernel_3 を作成。子の origin は Fork、upstream は上流。Git 2.52.0.windows.1 で Fork の main と実験用 lab/gr-sakura が同じ 02fb6759dfb2ba0abf11e4f18de27382e2ead06b を指すことを確認。親の初回コミット d2223c0 で除外した子を、このコミットに固定する submodule に変更。子のソース変更、ビルド、実機試験は未実施。[日々の手順](WORKFLOW.md)を参照。

## 完了

- 2026-12-27、通常版から起動した場合にも画像と同じステータスラインを使えるよう、プロジェクトの `.codex/config.toml` に設定を追加。モデルと推論強度、現在のディレクトリ、モデル、プロジェクト名、Git ブランチ、コンテキスト残量、使用率の順。Python 3.12 の tomllib で起動・再開に共通のランチャー設定との一致を確認。実画面の確認は未実施。

- ルートの起動用 CMD 3本を削除。VS Code の .vscode/bin/codex.cmd から scripts/Start-Authenticated.ps1 を経て npm 版を直接呼び出す。模擬環境で新規起動・再開の設定と引数、認証の引き継ぎ、終了コードを確認。ユーザーが専用 CMD から既存の会話を復元し、手動で終了できたことを確認。

- 実験用ルートで `git init -b main` を実行し、`git status` と子リポジトリ・診断ログの除外を確認。2026-12-27、公開リポジトリ https://github.com/grace2riku/RX-mtkernel_3_lab を作成し、親の origin に登録。GitHub 連携で public、サイズ 0 を確認。親の main の初回コミットは文書・設定・スクリプトの17ファイル。公開先は origin/main。Git 2.52.0.windows.1 で RX-mtkernel_3/ と artifacts/ の除外を確認。VS Codeに上流クローン用のタスクを追加。

- Windows の VS Code でこのフォルダを開いた新規ターミナルは `codex` で認証を引き継いで起動する設定に変更。既存の会話は `codex resume --last`。2026-12-27、PATH の優先順位に依存する設定を、既定プロファイル `RX lab PowerShell` でのエイリアス登録に変更。Windows PowerShell 5.1.26100.10248 で設定の初期化コマンドを実行し、模擬 npm 版が先に見つかる環境でも専用 CMD を経由することを確認。新規起動、`resume`、`resume --last`、サブフォルダからの ID 指定再開の引数を模擬ランチャーで確認。変更後の VS Code 統合ターミナルでの実起動は未確認。
- 空の作業ディレクトリからCodex用のAGENTS.md、文書、VS Codeタスク、環境診断を準備。
- 上流README、ファイルツリー、GR-SAKURA用サンプルと通信実装を参照。
- TOPPERS 2022年作品の公式資料と配布先を確認。
- ユーザー指定により、初回の開発環境はインストール済みCS+／CC-RXに確定。
- 診断スクリプトの構文解析と実行、VS CodeタスクJSONの読込みを確認。`-RequireTargetTools` は終了コード0で完了。
- 実機構成はE1デバッガ＋USBシリアル変換器に確定。ユーザー申告では別のWindows PCで動作確認済み。このPCで同じ構成を使用する。
- 接続済みGitHubツールでGR_SAKURA.mtpjの内容を調査。ファイル単体の参照であり、ローカルクローンではない。

## このPCで確認した環境

| 項目 | 確認結果 |
| --- | --- |
| OSシェル | Windows PowerShell 5.1 |
| Git | 2.52.0.windows.1 |
| CS+ for CC | インストール登録8.16.0091、製品版ファイルCubeSuite+Version.txtはV8.16.00。CubeSuiteW+.exeの内部ファイル版は9.16.00.09 |
| CC-RX | V3.08.00、ccrx/asrx/rlinkのファイルあり。ccrxの起動で版表示を確認。評価版で初回ビルド成功 |
| CC-RXの場所 | `C:\Program Files (x86)\Renesas Electronics\CS+\CC\CC-RX\V3.08.00\bin` |
| e² studio | RA FSP 6.3.0付属版あり。RX用環境としては未確認 |
| CMake／CTest／Ninja | ホスト試験では WinLibs 同梱の 3.30.1／3.30.1／1.12.1 を採用 |
| PC用C/C++コンパイラ | WinLibs の MinGW-w64 12.0.0、GCC／G++ 11.5.0 を採用 |
| Tera Term | 5.4.0のインストール登録あり |
| Renesas Flash Programmer | V3.25等のインストール登録あり。接続・書込みは未確認 |
| COMポート | Win32_SerialPort照会はアクセス拒否。.NET APIの照会は成功し、登録済みCOM名は0件。変換器・E1の接続状態は未確認 |

環境診断の最新結果は `artifacts/environment.json`。検出はファイルの存在確認が中心で、ビルド成功を意味しません。

既定のPowerShell実行ポリシーではスクリプト起動が拒否されました。READMEとVS Codeタスクは診断用子プロセスだけ `-ExecutionPolicy RemoteSigned` を指定する形で実行確認済みです。永続的なポリシー変更はしていません。

## GitHub直接通信の確認

2026-12-27、codex resume --last で保存済みの rx-github を読み込めない事例を確認。ユーザーの config.toml に権限定義はなく、scripts/Start-Authenticated.ps1 が起動時に渡す。ユーザーの確認では PowerShell が npm 版 codex.ps1 を選択。専用の .vscode/bin/codex.cmd に元のセッション ID を指定すると、GitHub アカウント確認を通過し、権限エラーは再発せず、対象の会話名と終了時の案内が表示された。ユーザーが会話の表示と手動終了を確認。旧設定で npm 版が優先された詳細な原因は未特定。

既存の gh ログインを引き継ぐ起動処理を追加した。Windows 側の gh で grace2riku を確認してからプロセス環境の GH_TOKEN を使う。Codex の子プロセスにも同じ権限が及ぶ。PowerShell 構文と gh のオプションを確認し、ダミー値で引数の転送、アカウント不一致時の停止、終了コードと後処理を検証した。2026-12-27、再起動後の rx-github で gh 2.86.0 の有効な認証元が GH_TOKEN、状態が success であることを確認。gh api user は grace2riku を返し、gh repo view は yuji-katori/RX-mtkernel_3 の main と READ 権限を確認。非アクティブな default は引き続きエラー。Git の ls-remote で上流 HEAD とローカル lab/gr-sakura の一致を確認。書き込み操作は未実施。

認証引き継ぎ導入前の 2026-12-27、rx-github の CodexSandboxOffline で GitHub CLI 2.86.0 が起動し、config.yml と hosts.yml の読み取りに成功。gh auth status は grace2riku を認識したが認証に失敗し、gh api user は HTTP 401。通常の Windows ユーザーとはキーリングが異なるため、この結果だけでは通常端末のトークン失効は判断できない。通常端末では前回ユーザーがログイン済みと確認。今回は再検証していない。Codex の GitHub 連携は grace2riku で認証済みと再確認した。認証設定の変更なし。

2026-12-27、Codex の rx-github で直接通信を確認。Schannel で SEC_E_NO_CREDENTIALS が発生したため、子リポジトリと接続テストに限定して OpenSSL を使用。証明書検証は有効。Git 2.52.0.windows.1 で ls-remote と fetch に成功。push は未実施。

## 上流取得結果（Fork 移行前の記録）

- origin は https://github.com/yuji-katori/RX-mtkernel_3.git
- main、origin/main、作業中の lab/gr-sakura の HEAD は 02fb6759dfb2ba0abf11e4f18de27382e2ead06b（V1.00.10g）。子リポジトリ内に AGENTS.md なし。
- 浅い部分クローンから通常のリポジトリへ移行。全95コミット、18タグ、作業ツリー883ファイル。部分取得設定を解除し、旧 .promisor マーカーを artifacts/previous-promisor-markers/ に退避。
- 遅延取得を無効にして全2,267オブジェクトを確認。git fsck --full は正常終了。作業ツリーは変更なし。
- Gitのユーザー共通ignoreファイルはアクセス拒否の警告あり。親の .gitignore は有効。

取得時点で未実施だった DefaultBuild は冒頭の記録を参照。
