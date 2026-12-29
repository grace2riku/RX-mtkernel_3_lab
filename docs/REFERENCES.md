# 参照資料

確認日：2026-12-27。第三者ソースの採用版とライセンスは導入時に記録します。

## 上流・ボード用ソース

- [RX-mtkernel_3](https://github.com/yuji-katori/RX-mtkernel_3)：GR-SAKURA対応、標準開発環境CS+／CC-RXの根拠。
- [GR-SAKURA用プロジェクト](https://github.com/yuji-katori/RX-mtkernel_3/blob/02fb6759dfb2ba0abf11e4f18de27382e2ead06b/mtkernel_3/ide/cs/GR_SAKURA.mtpj)：GitHubツールで内容を参照。ローカルでの読込み・ビルドは未実施。
- [GR-SAKURA用サンプル](https://github.com/yuji-katori/RX-mtkernel_3/blob/02fb6759dfb2ba0abf11e4f18de27382e2ead06b/mtkernel_3/kernel/usermain/usermain_gr_sakura_sample.c)：LED・タスク・CMT割込みの入口。
- [GR-SAKURAのT-Monitor通信](https://github.com/yuji-katori/RX-mtkernel_3/blob/02fb6759dfb2ba0abf11e4f18de27382e2ead06b/mtkernel_3/lib/libtm/sysdepend/gr_sakura/tm_com.c)：SCI0、ボーレート、ポーリング処理を確認。

## NT-Shell

- [Natural Tiny Shell公式](https://cubeatsystems.com/ntshell/)：シリアルread／writeを使った移植方法の入口。配布ソース、版、ライセンスは組込み時に確認。

## GoogleTest＋FFF

- [2022年TOPPERSコンテスト公式一覧](https://www.toppers.jp/contest.html)：対象作品と以下の公式配布資料へのリンク。
- [応募資料](https://www.toppers.jp/docs/contest/2022/I06_PST.pdf)
- [教材スライド](https://www.toppers.jp/docs/contest/2022/I06_slide.pdf)
- [教材サンプルコードZIP](https://www.toppers.jp/docs/contest/2022/I06_PST.zip)：2026-12-29 に取得。ZIP 内の Makefile、testTimerMain.cpp、結果集計用 main.py を読み、[導入計画](HOST-TESTS.md)に反映。教材のビルド・実行は未実施。取得時 SHA-256 は E5A7D58D08DEC8093F3247DEC45B3BF9A03EE98E1F726EBE7B7EC31E7C37419A。
- [GoogleTest](https://github.com/google/googletest)
- [GoogleTestのビルド説明](https://github.com/google/googletest/blob/main/googletest/README.md)
- [Fake Function Framework](https://github.com/meekrosoft/fff)

GR-SAKURA基板資料、RX63N／RX630のハードウェアマニュアル、μT-KernelのAPI仕様書は、次工程で対象品種・版に対応する公式資料を確認して追加します。

## CS+の操作

- [CS+ V8.16 コマンドライン操作](https://tool-support.renesas.com/autoupdate/support/onlinehelp/ja-JP/csp/V8.16.00/CS%2B.chm/po-ProjectOperation.chm/Output/po_function_command-nav-1.html)：CubeSuite+.exeの/bbによるビルドとCubeSuiteW+.exeのGUI起動の区別。
