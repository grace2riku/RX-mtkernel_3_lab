# 実験計画

| 段階 | 作業 | 完了条件 |
| --- | --- | --- |
| 0 | Codex用の環境準備 | AGENTS.md、診断、参照資料、作業順序を保存し診断を実行 |
| 1 | 上流取得と基準確認 | origin・HEADを記録し、GR_SAKURA.mtpjをビルド。実機でサンプルの期待動作を確認 |
| 2 | GoogleTest＋FFF の最小環境 [#1](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/1) | 同じ LED 制御の C を Windows と GR-SAKURA で確認。別 PC での初回・オフライン再現 [#5](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/5) は独立して追跡する |
| A | 組込みソフトウェアで有用なホスト単体テスト [#21](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/21) | [#23](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/23)・[#24](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/24)・[#25](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/25)・[#26](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/26)・[#27](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/27) の5例で境界や異常を再現し、出力・状態・復旧を検証。全例で下記の共通条件を満たす |
| B | RX対応μT-Kernel 3.0 のシステムコールを FFF で偽装する [#22](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/22) | [#28](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/28)・[#29](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/29)・[#30](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/30)・[#31](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/31)・[#32](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/32)・[#33](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/33) の6例で戻り値や出力引数を制御し、タスクの判断と資源返却を検証。全例で下記の共通条件を満たす |
| 3 | NT-Shell組込み | 取得版・ライセンスを固定。シェルのhelp、未知コマンド、行編集、入力待ち中の他タスク動作を確認 |
| 4 | 性能調査 | 条件を固定し、サービスコール・タスク切替・割込み応答・ROM/RAM/スタックを測定、再実行手順と生データを保存 |
| 5 | RX630移植 | 品種別の差分表、起動・tick・タスク・UART・割込み試験、GR-SAKURAでの回帰確認を保存 |

表は推奨順です。A・B は #2・#3 のホスト環境と #11 の CI を使います。#5 は #1 の確認項目ですが、A・B の着手条件には含めません。A 全例の完了を B の、B 全例の完了を NT-Shell の必須条件とはしません。

A・B の共通完了条件は、[各例の試験計画](HOST-TESTS.md)から対象 C、GoogleTest＋FFF、テスト仕様書・ケース一覧、ホストと GR-SAKURA それぞれの手順・結果、確認範囲の比較をたどれ、既存試験と CI が合格することです。ホストと実機の合否を分け、未実施は合格に含めません。

段階1では、上流の構成を極力保持して基準を作ります。サンプル選択など必要な変更は差分として記録します。各段階はソースリポジトリ内のブランチで管理し、ライブラリ導入や移植と基準確認を同じ変更に混ぜません。

## NT-Shellの組込み方針

- タスク内でNT-Shellを実行し、read／write／コマンド処理をアダプタに分ける。
- 最初のコマンドは `help` と版情報。性能測定コマンドは測定条件が決まってから追加する。
- 上流GR-SAKURAのT-Monitor通信実装はSCI0とポーリングを使う。既存の入出力関数を接続するだけでよいか、タスクを待ち状態にできる受信方式が必要か検討する。
- 出力の競合、長い行、空行、不正引数、受信エラーを確認する。必要なスタックとRAMを測る。
- 最初のサンプル動作確認が済んでから組み込む。

## 各実験の記録

`artifacts/<日付>-<テーマ>/` にビルドログ、map、シリアルログ、測定CSVを保存し、`docs/STATUS.md` から採用結果を追えるようにします。

記録項目：日時、目的、ソースHEADと未コミット差分、基板・MCU型番、クロック、ツール版とライセンス条件、最適化、エンディアン、カーネル設定、配線・機材、実行手順、期待値、観測値、判定、未解決事項。
