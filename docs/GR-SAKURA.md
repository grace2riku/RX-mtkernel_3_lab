# GR-SAKURAの初回動作確認

## 使用する機材

この PC では CS+／CC-RX と E2 Lite で D2 の点滅を確認しました。E1 は別の Windows PC で動作確認済みです。この PC での UART 試験は未実施です。

## 現在の取得状況

GitHubから履歴と全ファイルを取得済みです。作業ブランチは `lab/gr-sakura` です。親から `git -C RX-mtkernel_3 fetch origin` で Fork の更新を取得します。上流の更新は[開発手順](WORKFLOW.md)、別PCでのブランチ切替は[Git コマンド集](GIT-COMMANDS.md)を参照してください。

## 初回ビルド結果（2026-12-28）

子の 02fb675（V1.00.10g）の mtkernel_3 を `artifacts/gr-02fb675/` に複製し、ソースを変更せず CS+ V8.16.00 の /bb DefaultBuild でビルド。ログは同フォルダの build.log、成果物は mtkernel_3/ide/cs/DefaultBuild/ 直下の GR_SAKURA.abs、.mot、.map。1st は中間出力です。

- R5F563NBDxFP、RXv1、Little Endian。プロジェクトの記録は CC-RX V3.05.00。この PC では V3.08.00 に切り替わり、実行開始シンボルより前の領域の最適化は「いいえ」。リンクは -optimize=speed。
- 終了コード 0。成功 1、失敗 0。エラー 0 件、警告 5 件はいずれも W0561016。評価期間はビルド時点で残り 60 日、以後はリンクサイズ上限 128 KB。
- 最終マップで RAMDATA 8,185 B、ROMDATA 2,283 B、PROGRAM 8,330 B。usermain_gr_sakura_sample.obj のみが usermain を提供し、汎用 usermain.obj はリンクされていません。

### E2 Lite 設定保存後のリビルド（2026-12-28 23:21:11）

ユーザーが子 02fb675 の変更済み GR_SAKURA.mtpj で CS+ V8.16.00、CC-RX V3.08.00、DefaultBuild を実行。エラー 0、警告 4 件はいずれも W0561016（評価版残り 60 日、その後リンク上限 128 KB）。最終マップで LED 用 usermain を確認。初回と .mot の SHA-256 が一致し、.map は冒頭の日時だけ相違。.abs はサイズが異なり、内部の差分は未調査。品質記録、プロジェクト、最終出力を artifacts/gr-02fb675/rebuild-232111/ に保存。

## GR-SAKURA 実機での初回実行

標準版 GR-SAKURA（R5F563NBDDFP）、RX E2 Lite、JTAG 6 MHz、給電設定 3.3 V、ICLK 設定 96 MHz。子 02fb675 の CS+ 設定変更後に CC-RX V3.08.00 でリビルドした DefaultBuild/GR_SAKURA.abs を使用。保存した成果物との一致を確認し、ユーザーの上書き承認後に CS+ で「デバッグ・ツールへダウンロード」を実行。usermain_gr_sakura_sample.c の usermain 先頭（28行目、0xFFF021EC）で BREAK を確認。F5 相当の実行操作後に「実行中」と「Sleep」を確認。ユーザーが基板上の LED D2（PA1）の点滅を目視確認。既存サンプルの LED 動作試験は合格。周期測定、割込み・タスクの個別確認、リセット試験、UART 試験は未実施。

初回実行の後、[CS+ で割込みとタスクを追跡](LED-DEBUG.md)しました。86行目 → 80行目 → 79行目の順に停止を確認しています。

### D2 の点滅周期（計算上の目安、未測定）

D2（PA1）の点滅を確認します。500 ms の待ちが満了する前に CMT2 がタスクを起こすため、タイマ入力 48 MHz で通常動作なら約 100 ms ごとに反転し、点灯から次の点灯までは約 200 ms です。CMT3 のベクタ 31 は vector.src でカーネル側に割り当てられています。

点滅が見えない場合は、以下の順でブレークポイントを1つずつ試します。停止中の時間は点滅周期の測定に含めません。

| 確認する場所 | 見ること |
| --- | --- |
| usermain（このビルドで 0xFFF021EC） | サンプルに到達し、タスク生成と割込み登録が成功するか |
| cmt2_hdr（0xFFF022D4） | CMT2 割込みで tk_wup_tsk が呼ばれるか |
| tsk_a（0xFFF022B9）の LED 反転行 | 待ちから戻り PORTA.PODR.BIT.B1 が切り替わるか |

### この状態を別フォルダに復元する

親のタグに子の版も記録されています。開発中のフォルダを残し、親のルートから次のコマンドで取得します。取得後は CS+ で再ビルドします。

```powershell
git clone --branch gr-sakura-led-v1 --recurse-submodules https://github.com/grace2riku/RX-mtkernel_3_lab.git ../GR-SAKURA-led-v1
git -C ../GR-SAKURA-led-v1 submodule status
```

子の ID が `fd57318` で始まることを確認します。基準版を閲覧・再現するためのコピーです。

## 初回確認の流れ（D2 の目視まで確認済み）

1. READMEと `mtkernel_3/ide/cs/GR_SAKURA.mtpj` を読む。プロジェクトが要求するコンパイラ版、MCU、起動処理、リンカ配置、サンプルの登録状況を確認する。
2. CS+／CC-RXでビルドし、実際に使われた版・ライセンス条件・出力ファイル・mapを記録する。上流の要求とインストール版が違う場合は変更を記録する。
3. 実際の書込み手段、GR-SAKURAの接続、ジャンパ、電源、デバッガ設定、UART配線を確認する。
4. 対象と書込み手順が確定したら実機で確認する。リセット後の再現、LED、タスク・割込み、UARTをそれぞれ記録する。

## 上流で確認した入口

調査時コミット：`02fb6759dfb2ba0abf11e4f18de27382e2ead06b`。取得したHEADも一致しました。

GitHubツールで参照したプロジェクトには、デバイス選択 `R5F563NBDxFP`、ビルドモード `DefaultBuild`、Little Endian、最終コンパイラ版 `V3.05.00` が記録されています。このPCにはV3.08.00があるため、初回ビルドでは上記の版変更が発生しました。デバッガ用の保存設定には別の品種名 `R5F563NEDxFP` も含まれるため、接続時には実際のGR-SAKURAの型番に合わせます。

| 対象 | 上流内のパス |
| --- | --- |
| 基本プロジェクト | `mtkernel_3/ide/cs/GR_SAKURA.mtpj` |
| Ethernet付きプロジェクト | `mtkernel_3/ide/cs/GR_SAKURA_T4.mtpj`（最初の対象にはしない） |
| 汎用エントリ | `mtkernel_3/kernel/usermain/usermain.c` |
| ボード用サンプル | `mtkernel_3/kernel/usermain/usermain_gr_sakura_sample.c` |
| 起動・クロック | `mtkernel_3/kernel/sysdepend/gr_sakura/` |
| T-Monitor通信 | `mtkernel_3/lib/libtm/sysdepend/gr_sakura/tm_com.c` |

子の 02fb675 では両ファイルが GR_SAKURA.mtpj に登録され、どちらにも usermain の定義があります。最終リンクで選択されたのは LED サンプルです。GR-SAKURA用サンプルにはD2（PA1）の反転、CMT2割込みによるタスク起床、任意のOS管理外CMT3割込みの記述があります。LED点滅の周期は有効な割込みと起床条件で変わるため、500msという待ち引数だけから判断しません。

通信実装は `USE_COM` が有効な場合にSCI0（P20=TXD0、P21=RXD0）を使い、ボーレート定義は115200です。ピンが基板のどの端子に出るか、信号レベル、その他の通信設定は基板資料と実際の初期化から確定します。USB接続だけでこのUARTへ接続できるとは仮定しません。

## 実機確認前に埋める項目

- ユーザー確認済みの構成は E1 と基板を14ピンで接続し、E1 から給電。ジャンパは別 PC で動作したときのまま。以前の給電電圧と基板リビジョンは未確認。
- 2026-12-28、PC 側 USB 接続後に Renesas E-Series USB Driver 4.0.0.1 を検出。E1usb.sys が Windows のポリシーでブロックされコード 39。CS+ から接続する前にドライバーの正常動作が必要。[ルネサスの注意事項 Rev.1.10 第3章](https://www.renesas.com/ja/document/tnn/notes-emulator-and-flash-memory-programmer-products-notice-regarding-changes-windows-driver-policy) を参照。GR_SAKURA.mtpj の保存設定は給電あり、3.3 V。実機や以前の設定との一致は未確認。
- シリアル変換器：使用する方針。端子、信号レベル、COM番号、通信設定はこのPCで未確認
- D2 の点滅は目視確認済み。周期は未測定
- ビルドは評価版で成功。書込みと実行開始を確認

ビルド成功、書込み成功、実機動作確認を別々に判定します。

## E2 Lite の接続状況

ユーザーが14ピン接続と [MCU の実刻印 R5F563NBDDFP](https://www.renesas.com/en/products/rx63n/part-details/r5f563nbddfp-v0) を確認。CS+ の R5F563NBDxFP と一致。配線後も Windows で E2 Lite は OK（CM_PROB_NONE）。この後、JTAG 接続とダウンロードに成功。

1. 基板と切り離した E2 Lite 単体を PC の USB に接続し、Windows で Renesas E2 Lite の状態を確認する。2026-12-28、この PC で E2 Lite の USB 認識を確認済み（状態 OK、問題コード 0、WINUSB 3.0.0.0）。
2. E2 Lite 付属の14ピンケーブルを使う。20ピン変換は不要。基板接続前に MCU の実刻印、1番ピンの向き、電源条件を照合する。給電機能は 3.3 V、最大 200 mA。標準版 GR-SAKURA 単体で、拡張基板・外付け回路なし、基板側 USB と外部電源は取り外し済み（ユーザー確認）。消費電流は未確認。USB 単体確認後はいったん E2 Lite の USB を外し、無通電で14ピンを接続してから PC の USB に戻す。[E2 Lite マニュアル 2.5.2](https://www.renesas.com/ja/document/mat/e2-emulator-lite-rte0t0002lkce00000r-manual#page=24) を参照。
3. CS+ で E2 Lite を選択し、JTAG クロックは最大 6 MHz。GR_SAKURA.mtpj の保存値 16.5 MHz は流用しない。[E2 Lite と E1 の比較](https://www.renesas.com/ja/software-tool/e2-emulator-lite-support)

[ルネサスのドライバー対策 第2章](https://www.renesas.com/ja/document/tnn/notes-emulator-and-flash-memory-programmer-products-notice-regarding-changes-windows-driver-policy) ／ [RX 接続資料](https://www.renesas.com/en/document/mat/e1e20e2-emulator-e2-emulator-lite-additional-document-manual-notes-connection-rx-devices)

### CS+ の画面と起動コードの照合（2026-12-28）

RX E2 Lite、JTAG 6 MHz、EXTAL 12 MHz、供給設定 3.3 V、非接続を画面で確認。変更前の画面の「動作周波数[MHz]」は 100.0000。初回リンクの hwsetup.obj に対応する kernel/sysdepend/gr_sakura/hwsetup.c と include/sys/sysdepend/gr_sakura/sysdef.h では ICLK は 96 MHz。接続前に[動作周波数（ICLK）](https://tool-support.renesas.com/autoupdate/support/onlinehelp/ja-JP/csp/V6.00.00/CS%2B.chm/DebugTool-RX.chm/Output/db_kinou_config_E12.html)を 96.0000 に変更済み。保存後に R5F563NBDxFP 用の設定で 96 MHz と JTAG 6 MHz を確認。実機のクロック測定は未実施。

## E1とシリアルの初回確認手順

1. 同じ機材・配線・電源設定を用意し、WindowsのデバイスマネージャーでE1とUSBシリアル変換器の認識を確認する。
2. CS+でGR_SAKURA.mtpjを開き、実際のMCU型番、ビルド対象のusermain、CC-RX版を確認してビルドする。
3. デバッグツールをE1にし、既存環境とターゲット給電設定・接続設定を照合する。プロジェクトの保存設定をそのまま接続条件として使わない。
4. 生成されたGR_SAKURA.absを対象として接続・ダウンロード・実行を行い、リセット後も期待するLED動作やタスク動作が再現するか確認する。
5. Tera Termで変換器のCOMポートを開く。ボーレートはソース定義の115200を起点とし、データ長・パリティ・ストップビット・フロー制御は動作済み環境と初期化処理に合わせる。
6. UARTの確認にはUSE_COMと実際の送信処理が有効か調べる。LEDサンプルの実行だけではUART出力確認は完了しない。

コマンドラインビルドは、公式のCS+ V8.16マニュアルに従い `CubeSuite+.exe /bb DefaultBuild <プロジェクトパス>` を使用できます。初回ビルドで使用しました。根拠は [REFERENCES.md](REFERENCES.md) を参照してください。
