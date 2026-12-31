# 学習ノート

実験中に立ち止まった疑問と、コードを読んで分かったことを残す。動かし方を試すときは [GoogleTest＋FFF の練習手順](HOST-TESTS-GUIDE.md) も参照。

## 目次

- [01 スイッチのチャタリング対策をどうテストするか](#01-スイッチのチャタリング対策をどうテストするか)
  - [判定の仕組み](#判定の仕組み) → [入力を手で追う](#入力を手で追う) → [実機とPCの違い](#実機とpcの違い)
  - [3周期をそのまま書く](#3周期をそのまま書く) → [実際のテストを読む](#実際のテストを読む) → [何を確認できたか](#何を確認できたか)

## 追記方法

下のひな形を末尾にコピーし、番号を一つ進める。疑問に答える具体例を一つ選び、後から同じ版を読めるようにソースへのリンクを付ける。目次に新しい節へのリンクを追加し、プレビューで移動できるか確かめる。

```markdown
## 02 題名

YYYY-MM-DD ｜ 関連 Issue [#番号](URL)

**疑問**　どこで迷ったか。

**具体例と解説**　入力や操作を一つ選び、予想と実際の動きを順に追う。

**理解したこと**　次に使える考え方と、まだ確認していないこと。

**参照先**　[コードや資料の名前](URL)
```

## 01 スイッチのチャタリング対策をどうテストするか

2026-12-31 ｜ [#21 組込みのホスト単体テスト](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/21) ／ [#23 スイッチ入力](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/23)

**疑問**　スイッチを1回しか押していないのに、設定値が3増えた。どうすればこの現象を PC で再現し、対策が効いたと判断できるだろうか。

### 判定の仕組み

機械式スイッチでは、接点が安定するまで短時間に接触と離脱を繰り返すことがある。これをチャタリングという。押したときの様子を、上段が ON、下段が OFF の波形で描いてみる。

```text
                  時間 →
指の操作       ┌──────────────────
          ─────┘
接点の入力     ┌─┐ ┌─┐ ┌──────────
          ─────┘ └─┘ └─┘
立ち上がり     ↑   ↑   ↑
```

立ち上がるたびに設定値を増やすと、この例では3増える。そこで一定の間隔で入力を読み、**今の確定状態と違う値が3回続いたら切り替える**。押下が確定した瞬間だけ通知する。解放も3回続くまで待つので、押している途中に一瞬 OFF が混じっても再受付しない。

[button.h](https://github.com/grace2riku/RX-mtkernel_3/blob/973a1dd08f5e6b1607cfec21c02dd82d089dfb18/mtkernel_3/kernel/usermain/app/button.h) の `ButtonState` は、次の周期まで覚えておく二つの値を持つ。

| 変数 | 意味 | 初期値 |
| --- | --- | --- |
| `pressed` | 確定状態。0 は解放、1 は押下 | 0 |
| `consecutive` | 確定状態と違う入力が続いた回数 | 0 |

[button.c](https://github.com/grace2riku/RX-mtkernel_3/blob/973a1dd08f5e6b1607cfec21c02dd82d089dfb18/mtkernel_3/kernel/usermain/app/button.c) の次の関数を、入力を読むたびに1回呼ぶ。引数は毎回同じ構造体のアドレスを渡す。

```c
enum { STABLE_SAMPLES = 3 };

void button_step(ButtonState *state)
{
    int sample = button_read();

    if (sample == state->pressed) {
        state->consecutive = 0;
        return;
    }
    if (++state->consecutive == STABLE_SAMPLES) {
        state->consecutive = 0;
        state->pressed = sample;
        if (sample) {
            button_notify();
        }
    }
}
```

1. `sample` は今読んだ値。確定状態と同じなら、それまで数えた回数をクリアして終了する。長押し中の ON もここで終了する。
2. 違う値なら `++` で先に1増やしてから3と比較する。1回目と2回目は状態を変えず、次の呼出しを待つ。
3. 3回目でカウンタを戻し、状態を更新する。`if (sample)` が成立するのは ON のときだけ。解放時は通知せず、次の押下に備える。

### 入力を手で追う

各ケースは解放、連続回数 0、通知累計 0 から開始する。表の各行は `button_step` を1回呼んだ**直後**。入力と確定状態は 1 が ON、0 が OFF。まず入力だけを見て、いつ通知されるか予想してみよう。

テストが毎周期比較するのは読出し回数、確定状態、通知累計。連続回数は処理を理解するために補った。3回目にはすでに 0 に戻っている。

#### A1-01　ON が2回で途切れたら

3回の直前で止める境界値テスト。2回で押下を確定する不具合を検出する。

| 周期 | 入力 | 連続回数 | 確定状態 | 通知累計 | 判定 |
| ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 1 | 1 | 0 | 0 | 押下待ち |
| 2 | 1 | 2 | 0 | 0 | 押下待ち |
| 3 | 0 | 0 | 0 | 0 | 連続が途切れる |

#### A1-02　交互入力の後に押したら

5周期目は通算3回目の ON だが、連続ではまだ1回目。OFF でカウンタを戻し忘れるとここで誤検出する。

| 周期 | 入力 | 連続回数 | 確定状態 | 通知累計 | 判定 |
| ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 1 | 1 | 0 | 0 | 押下待ち |
| 2 | 0 | 0 | 0 | 0 | 連続が途切れる |
| 3 | 1 | 1 | 0 | 0 | 押下待ち |
| 4 | 0 | 0 | 0 | 0 | 連続が途切れる |
| 5 | 1 | 1 | 0 | 0 | 押下待ち |
| 6 | 1 | 2 | 0 | 0 | 押下待ち |
| 7 | 1 | 0 | 1 | 1 | 押下確定・通知 |

#### A1-03　長押し中に一瞬離れたら

6周期目まで押し続け、7〜8周期目だけ離す。ここで再受付すると11周期目に余分な通知が出る。14周期目に解放した後の再押下も確認する。

| 周期 | 入力 | 連続回数 | 確定状態 | 通知累計 | 判定 |
| ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 1 | 1 | 0 | 0 | 押下待ち |
| 2 | 1 | 2 | 0 | 0 | 押下待ち |
| 3 | 1 | 0 | 1 | 1 | 押下確定・通知 |
| 4 | 1 | 0 | 1 | 1 | 状態を維持 |
| 5 | 1 | 0 | 1 | 1 | 状態を維持 |
| 6 | 1 | 0 | 1 | 1 | 状態を維持 |
| 7 | 0 | 1 | 1 | 1 | 解放待ち |
| 8 | 0 | 2 | 1 | 1 | 解放待ち |
| 9 | 1 | 0 | 1 | 1 | 連続が途切れる |
| 10 | 1 | 0 | 1 | 1 | 状態を維持 |
| 11 | 1 | 0 | 1 | 1 | 状態を維持 |
| 12 | 0 | 1 | 1 | 1 | 解放待ち |
| 13 | 0 | 2 | 1 | 1 | 解放待ち |
| 14 | 0 | 0 | 0 | 1 | 解放確定 |
| 15 | 1 | 1 | 0 | 1 | 押下待ち |
| 16 | 1 | 2 | 0 | 1 | 押下待ち |
| 17 | 1 | 0 | 1 | 2 | 押下確定・通知 |

**なぜ最後の通知数だけでは足りないのか。** A1-02 で5周期目に誤って通知し、その後は一度も通知しない実装を考える。最終的な通知は正しく1回に見える。5周期目の期待値 0 と比較すれば、2周期早いことが分かる。

### 実機とPCの違い

```text
GR-SAKURA                            PC
usermain で待ってから呼ぶ            GoogleTest から呼ぶ
           ↓                                  ↓
     button_step()     ← 同じ C 関数 →    button_step()
       ├─ button_read()    PA7 を読む       ├─ button_read()    配列から返す
       └─ button_notify()  カウンタを増やす └─ button_notify()  呼出しを記録
```

[実機の処理](https://github.com/grace2riku/RX-mtkernel_3/blob/973a1dd08f5e6b1607cfec21c02dd82d089dfb18/mtkernel_3/kernel/usermain/usermain_gr_sakura_sample.c) は SW2 の PA7 が Low のときに論理値 1 を返し、通知のたびに `button_press_count` を増やす。PC ではこの2関数を FFF（Fake Function Framework）で用意する。GoogleTest はテストを実行し、実際の結果と期待値を比較する。

PC では1回呼ぶと1周期進む。待ち時間を入れずに、同じ揺れを何度でも与えられる。

### 3周期をそのまま書く

A1-01 を、準備（Arrange）、実行（Act）、検証（Assert）の順に書く。この三つの頭文字を取って AAA と呼ぶ。以下はループを展開した説明用の独立した例。実際のテストとは別にビルドする。

```cpp
#include <gtest/gtest.h>
#include "fff.h"
#include "button.h"

DEFINE_FFF_GLOBALS;
FAKE_VALUE_FUNC(int, button_read);
FAKE_VOID_FUNC(button_notify);

TEST(ButtonExample, RejectsTwoOnSamples)
{
    // 準備
    ButtonState state{};
    RESET_FAKE(button_read);
    RESET_FAKE(button_notify);
    FFF_RESET_HISTORY();
    ASSERT_EQ(0, state.pressed);
    int inputs[] = {1, 1, 0};
    SET_RETURN_SEQ(button_read, inputs, 3);

    button_step(&state);                         // 実行。1回目は ON
    EXPECT_EQ(1u, button_read_fake.call_count);   // 検証。読出しは1回
    EXPECT_EQ(0, state.pressed);                  // まだ解放
    EXPECT_EQ(0u, button_notify_fake.call_count); // 通知なし

    button_step(&state);                         // 2回目も ON
    EXPECT_EQ(2u, button_read_fake.call_count);
    EXPECT_EQ(0, state.pressed);
    EXPECT_EQ(0u, button_notify_fake.call_count);

    button_step(&state);                         // 3回目は OFF
    EXPECT_EQ(3u, button_read_fake.call_count);
    EXPECT_EQ(0, state.pressed);
    EXPECT_EQ(0u, button_notify_fake.call_count);
}
```

- `TEST` にテストのグループ名とケース名を渡す。`ButtonState state{}` は C での `ButtonState state = {0};` と同様に両メンバーを 0 にする。
- `DEFINE_FFF_GLOBALS` は呼出し順などを記録する領域を定義する。`FAKE_VALUE_FUNC` は int を返す入力関数、`FAKE_VOID_FUNC` は戻り値のない通知関数を生成する。
- `SET_RETURN_SEQ(button_read, inputs, 3)` は「次に読まれたら 1、次も 1、その次は 0」と予約する。ここで入力を消費することはない。`button_step` の中で `button_read()` が呼ばれると次の値が返る。
- `EXPECT_EQ(期待値, 実際の値)` は不一致を記録して続ける。`ASSERT_EQ` は不一致なら現在の関数を終了する。初期条件が崩れたときはそこで止め、各周期の違いは続けて調べる。
- `call_count` は各関数が呼ばれた累計。例えば2周期目に読出しが3回なら余分に読んでいる。`2u` の `u` は符号なし整数を表す。

### 実際のテストを読む

[button_test.cpp](https://github.com/grace2riku/RX-mtkernel_3_lab/blob/0da9d4402369bdb4dc2eb1aba99f69e9e19ae8af/tests/host/button_test.cpp) では、同じ準備と比較を3ケースで共有する。まず A1-01 の呼出し側を読む。

```cpp
TEST_F(ButtonTest, RejectsTwoOnSamples)
{
    int inputs[] = {1, 1, 0};
    check(inputs, "000", "000");
}
```

`TEST_F` の F はフィクスチャ。各ケースのために GoogleTest が新しい `ButtonTest` オブジェクトを作る。そこに `ButtonState state{};` があるので、前のケースの押下状態を引き継がない。テスト本体の直前に次の準備も自動で実行される。

```cpp
void SetUp() override
{
    RESET_FAKE(button_read);
    RESET_FAKE(button_notify);
    FFF_RESET_HISTORY();
}
```

各 `RESET_FAKE` は関数ごとの回数や戻り値の設定を初期化する。`FFF_RESET_HISTORY` は関数をまたぐ呼出し順の履歴をリセットする。これを毎周期行うと通知累計が消えてしまうので、ケースの開始時に一度だけ行う。

次の `check` が、説明用コードで3回繰り返した実行と検証をまとめている。

```cpp
template <size_t N>
void check(int (&inputs)[N], const char (&pressed)[N + 1],
           const char (&notifications)[N + 1])
{
    ASSERT_EQ(0, state.pressed);
    SET_RETURN_SEQ(button_read, inputs, N);
    for (size_t i = 0; i < N; ++i) {
        SCOPED_TRACE(i + 1);
        button_step(&state);
        EXPECT_EQ(i + 1, button_read_fake.call_count);
        EXPECT_EQ(pressed[i] - '0', state.pressed);
        EXPECT_EQ(unsigned(notifications[i] - '0'), button_notify_fake.call_count);
    }
}
```

**引数を読む。** `int (&inputs)[N]` は要素数 N の配列を参照で受け取る。C++ のテンプレートが入力から N を決めるので、A1-01 は 3、A1-02 は 7、A1-03 は 17 になる。期待値の文字列は末尾の終端文字 `\0` を含むため長さは N + 1。例えば `"000"` は4要素になる。桁数が違う文字列を渡すとコンパイル時に分かる。

**ループを1回だけ追う。** A1-02 の7周期目なら `check(inputs, "0000001", "0000001")` の最後の桁を使う。添字は 0 からなので `i = 6`。

| 式 | この周期での意味 |
| --- | --- |
| `SCOPED_TRACE(i + 1)` | 失敗時の診断に周期番号 7 を添える |
| `button_step(&state)` | 7個目の入力 1 を読み、3回連続の ON が成立する |
| `i + 1` | 入力を読んだ累計が 7 回か確かめる |
| `pressed[6] - '0'` | 文字 `'1'` から `'0'` を引いた整数 1 と確定状態を比べる |
| `unsigned(notifications[6] - '0')` | 通知累計の期待値 1 を `call_count` と同じ符号なし整数にして比べる |

A1-03 の最後は次のように書かれている。C++ では隣り合う文字列がつながるので、空白はデータに入らない。

```cpp
check(inputs, "001111" "11" "111" "110" "001",
              "001111" "11" "111" "111" "112");
```

上は確定状態、下は通知累計。4番目のまとまりを見ると、解放により上は `110` と変わり、下は `111` のまま。最後の `112` で初めて2回目の通知が出る。1文字で1周期を表すため、累計が10以上になる題材には整数配列が向いている。

### 何を確認できたか

[#23 の試験記録](https://github.com/grace2riku/RX-mtkernel_3_lab/blob/0da9d4402369bdb4dc2eb1aba99f69e9e19ae8af/docs/STATUS.md) を、テスト駆動開発の流れに沿って振り返る。

- **Red（失敗）**　入力変化を即時に反映すると、新規3件が失敗し、既存4件は合格した。誤検出をテストが捉えた。
- **Green（成功）**　連続3回で確定すると、macOS で全7件が合格した。CTest の 3/3 は実行ファイルの数。内訳は最小試験1件、LED 3件、スイッチ3件。
- **Refactor（整理）**　重複をまとめるときは、上の展開例と `check` のように同じ入力に同じ検証が残るかを見比べ、再実行で確かめる。展開例はこのノートの説明用に用意した。

**理解したこと**　実機で狙いにくい揺れも、入力の列にすれば繰り返せる。関数を呼ぶたびに「いつ状態が変わったか」と「何回通知したか」を別々に確認すると、早すぎる通知と重複通知を区別できる。

**実機に残る確認**　3回はこの例の仕様。`tk_dly_tsk(10)` の 10 ms は要求待ち時間で、押してから確定までが必ず 30 ms という意味ではない。最初に読み取るタイミングとタスクの実行遅れが影響する。GR-SAKURA での極性、接点波形、読出し間隔、通知数は未確認。製品では揺れの長さと許容応答時間を基に周期と回数を見直す。

**参照先**　[試験仕様と実機手順](https://github.com/grace2riku/RX-mtkernel_3_lab/blob/0da9d4402369bdb4dc2eb1aba99f69e9e19ae8af/docs/BUTTON-DEBOUNCE.md) ／ [親のテストとビルド設定](https://github.com/grace2riku/RX-mtkernel_3_lab/tree/0da9d4402369bdb4dc2eb1aba99f69e9e19ae8af/tests/host) ／ [子の共通 C とヘッダ](https://github.com/grace2riku/RX-mtkernel_3/tree/973a1dd08f5e6b1607cfec21c02dd82d089dfb18/mtkernel_3/kernel/usermain/app)。リンクは #23 の検証時の版に固定した。

[目次へ戻る](#目次)
