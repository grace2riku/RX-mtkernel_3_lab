# A-1　スイッチのチャタリングと再押下（[#23](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/23)）

短いノイズによる誤通知、長押しによる重複通知、解放後の押下の取りこぼしを検出する。

## 判定仕様とホスト試験

子の [button.h](../RX-mtkernel_3/mtkernel_3/kernel/usermain/app/button.h) の ButtonState を毎回ゼロ初期化する（解放、連続回数 0）。[button.c](../RX-mtkernel_3/mtkernel_3/kernel/usermain/app/button.c) の button_step は1周期に1回だけ入力を読む。確定状態と異なる入力が3回続くと状態を更新し、押下への遷移だけを通知する。途中で確定状態に戻ると連続回数は 0 に戻る。

[ButtonTest](../tests/host/button_test.cpp) は各ケースで FFF の入力・通知と履歴をリセットし、SET_RETURN_SEQ で入力を与える。各桁が1周期、空白は区切り。1 は ON、0 は OFF。各周期の読出し累計は周期番号と一致し、通知累計は 0 から始まる。

| ID・観点 | 入力 | 確定状態 | 通知累計 | ButtonTest のテスト名 |
| --- | --- | --- | --- | --- |
| A1-01　2回のノイズ | 110 | 000 | 000 | RejectsTwoOnSamples |
| A1-02　交互入力後の3回目 | 1010 111 | 0000 001 | 0000 001 | RequiresThreeConsecutiveOnSamples |
| A1-03　長押し、解放不足、再押下 | 111111 00 111 000 111 | 001111 11 111 110 001 | 001111 11 111 111 112 | RearmsOnlyAfterThreeOffSamples |

## 実行と結果

親ルートで[依存を準備](HOST-TESTS.md)し、Windows PowerShell で `./scripts/Test-Host.ps1 -BuildName a1`、macOS では `./scripts/test-host.sh` を実行する。終了 0、CTest 3/3、表示された結果フォルダの host_smoke.xml 1件、host_led.xml 3件、host_button.xml 上記3件が全て実行済みで失敗・エラーなしを確認する。版、環境、実測値は [STATUS](STATUS.md) の #23 に記録。

## GR-SAKURA での確認手順と記録

1. ホスト試験と同じ子の版で [GR_SAKURA.mtpj](../RX-mtkernel_3/mtkernel_3/ide/cs/GR_SAKURA.mtpj) を CS+／CC-RX の DefaultBuild でリビルドする。ビルドログとマップで usermain_gr_sakura_sample.c、led.c、button.c が各1回、tests/host、GoogleTest、FFF、fake の混入がないことを確認する。
2. RX63N、E1、対象基板と書込み許可を確認する。[端子表](https://mdrtech-monologue.blogspot.com/2013/01/gr-sakura.html)と[ルネサスの GPIO 解説](https://www.renesas.com/ja/support/engineer-school/mcu-programming-peripherals-01-gpio)を基に、[実機側](../RX-mtkernel_3/mtkernel_3/kernel/usermain/usermain_gr_sakura_sample.c)では SW2 を PA7 入力、Low で押下としている。対象基板の回路図と PORTA.PIDR.BIT.B7 の実測で解放 1、押下 0 を確認する。
3. usermain で tk_dly_tsk(10) の後に1回読む。10 ms は要求待ち時間。LED タスクの起床周期とは独立している。測定用ビルドで読出しのたびに空き GPIO を反転し、SW2 波形と隣接エッジ間隔の最小・最大を記録する。使用端子の競合を事前に確認し、測定後は元の版に戻す。停止中の時間は含めない。
4. SW2 を離して起動し、E1 で button_press_count が 0 であることを確認する。下表を順に実行し、操作前後の差を比較する。手操作でサンプル数を特定できない場合、境界の合否は保留する。既存 D2 の点滅も確認する。

| 操作 | 期待する増分 | 観測値 | 判定 |
| --- | --- | --- | --- |
| ON が2サンプル以内の短押し後に解放 | 0 | — | 未実施 |
| ON が3サンプル以上続くまで押し、そのまま保持 | 最初に +1、保持中 +0 | — | 未実施 |
| OFF が3サンプル以上続いてから再び ON を3サンプル以上維持 | +1（累計2） | — | 未実施 |

ホストで再現できるのは論理入力列に対する状態と通知。接点波形、極性、実際の読出し間隔や負荷の影響は実機で確認する。製品では実測した揺れの長さと許容応答時間から周期と連続回数を選び直す。起動時から押されていれば3回目に通知する仕様と、観測用カウンタの代わりに使う通知先も見直す。
