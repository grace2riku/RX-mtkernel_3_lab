# Git コマンド集（必要なときだけ参照）

初めての方は[日々の開発手順](WORKFLOW.md)からお読みください。以下は目的別の例です。上から続けて実行する必要はありません。

```text
yuji-katori/RX-mtkernel_3                 上流
    |  更新を取り込む (子の upstream)
    v
grace2riku/RX-mtkernel_3                 子の origin (公開 Fork)
    main -------- A                      上流に合わせる
                   \
    lab/gr-sakura   A ---- B ---- C      実験を進める
                    ^             ^
                    |             |      採用した子のコミット
    main --------- P1 ---------- P2      実験手順と結果
grace2riku/RX-mtkernel_3_lab             親の origin
```

たとえば P1 は基準 A、P2 は動作確認済みの C を記録します。B は開発途中なので親の更新を省けます。親が保存するのは子のコミット ID です。Fork のブランチが進んでも P1 からは A を再現できます。

## 1. 作業開始時に現在地を確認する

以下は原則として実験室のルートで実行します。`git -C RX-mtkernel_3` はそのコマンドだけ子で実行する書き方です。各行の結果を確認し、エラーがあれば次へ進む前に原因を調べます。

```powershell
git status -sb
git -C RX-mtkernel_3 status -sb
git -C RX-mtkernel_3 remote -v
git submodule status
git ls-tree HEAD RX-mtkernel_3
git -C RX-mtkernel_3 rev-parse HEAD
```

移行直後の親は `main`、子は `lab/gr-sakura`。最後の2行で親の記録と子の現在地を比較します。どちらも `02fb675` で始まれば初回の基準です。今後の実験で値は変わります。

| 表示 | 意味と次の操作 |
| --- | --- |
| submodule の ID の前が空白 | 子の HEAD と親のインデックスが一致。未保存の変更は子の status で確認 |
| `-` | 子が未取得。下の初期化手順へ |
| `+` | 子が別のコミット。親で `git diff --submodule=log` を確認 |
| `U` | 親で参照が競合。双方の変更と採用する子の ID を確認してから解決 |
| 子に `HEAD (no branch)` | 固定版の確認には正常。編集前に作業ブランチへ切り替える |

## 2. 今日の目的に合わせて始める

**昨日の続きを同じ PC で行う**場合、子が目的のブランチならそのまま続けます。毎朝の submodule update は不要です。親子に未保存の変更があるときは先にそれぞれで保存し、ブランチ切替や更新を保留します。

**別 PC で初めて取得する**場合だけ、作業先の一つ上で実行します。

```powershell
git clone --recurse-submodules https://github.com/grace2riku/RX-mtkernel_3_lab.git
Set-Location RX-mtkernel_3_lab
git -C RX-mtkernel_3 remote add upstream https://github.com/yuji-katori/RX-mtkernel_3.git
```

upstream は PC ごとの設定です。既に存在する場合は追加を省きます。親だけを取得済みの場合は先に下の初期化を行います。旧構成の独立クローンが同じ場所に残る別 PC では、その履歴と作業を保ち、別の空きフォルダで新規取得してください。

**親が記録した実験を再現する**場合は親の main で実行します。初期化だけなら2行目からです。

```powershell
git pull --ff-only origin main
git submodule update --init --recursive
git submodule status
```

この状態で CS+ から `RX-mtkernel_3/mtkernel_3/ide/cs/GR_SAKURA.mtpj` を開きます。CS+、CC-RX、機器の準備は別途必要です。

**Fork の最新の実験ブランチで編集する**場合は次を実行します。親の固定版より先へ進むことがあります。

```powershell
git -C RX-mtkernel_3 fetch origin
git -C RX-mtkernel_3 switch lab/gr-sakura
git -C RX-mtkernel_3 pull --ff-only origin lab/gr-sakura
```

固定版から新しい実験を始めるなら、固定版の状態で `git -C RX-mtkernel_3 switch -c feature/ntshell` のように分岐します。既存ブランチに戻るときは `-c` を外します。

<a id="save"></a>

## 3. 例として LED の変更を保存する

以下は将来の例です。最初に既存サンプルの基準結果を保存します。対象ソースのプロジェクト登録を確認し、編集、CS+ ビルド、許可された実機確認を行います。実測していない結果には「未実施」と記載します。

```text
子で編集 -> 差分確認 -> 子を commit -> Fork に push
                                         |
親で記録 <- 採用する子の ID を確認 <-----+
    |
    +-> 文書と子の参照を add -> 親を commit -> 親を push
```

### 子の変更を Fork に保存

```powershell
git -C RX-mtkernel_3 status -sb
git -C RX-mtkernel_3 diff
git -C RX-mtkernel_3 add -- mtkernel_3/kernel/usermain/usermain_gr_sakura_sample.c
git -C RX-mtkernel_3 diff --cached
git -C RX-mtkernel_3 commit -m "GR-SAKURA の LED 点滅周期を変更"
git -C RX-mtkernel_3 push -u origin lab/gr-sakura
git -C RX-mtkernel_3 rev-parse HEAD
git -C RX-mtkernel_3 ls-remote origin refs/heads/lab/gr-sakura
```

最後の2つの ID が一致すれば、今のコミットが Fork のブランチ先端にあります。子の push が失敗したときは親の公開を待ちます。親だけ push しても子のソースは転送されません。

### 採用する時点で親に記録

`docs/GR-SAKURA.md` に子の ID、変更点、ツール版、ビルド条件、期待値と観測値を記録し、`docs/STATUS.md` を更新します。ログは `artifacts/` に置きます。親子とも公開なので機密資料、認証情報、機器の個体情報を含めないでください。

```powershell
git diff --submodule=log
git add -- RX-mtkernel_3 docs/GR-SAKURA.md docs/STATUS.md
git diff --cached --submodule=log
git commit -m "LED 点滅実験の条件と使用コミットを記録"
git push origin main
git status -sb
git -C RX-mtkernel_3 status -sb
```

文書だけの日は親で該当ファイルだけを add、commit、push します。子の参照も更新するかは `git diff --cached --submodule=log` で判断できます。VS Code でも「ソース管理」で親と子のどちらを選択しているか確認します。

## 4. 大きな変更と上流更新

**NT-Shell などの機能追加**は子の `lab/gr-sakura` から分岐し、作業単位でコミットします。以下の前半と後半は別のタイミングで実行します。

```powershell
git -C RX-mtkernel_3 switch -c feature/ntshell
# 編集とコミット後
git -C RX-mtkernel_3 push -u origin feature/ntshell
```

採用時は Fork 内で `feature/ntshell` から `lab/gr-sakura` にマージし、統合結果を確認します。GitHub の PR を使う場合はマージ先の所有者が grace2riku であることを確認します。手元では「2」で実験ブランチを更新し、「3」で統合後の ID を親に記録します。

<a id="upstream"></a>

### フォーク元の更新を取り込む

**上流の変更を検討する日**は子で以下を実行します。fetch と log だけなら作業ファイルは変わりません。

```powershell
git -C RX-mtkernel_3 fetch upstream --tags
git -C RX-mtkernel_3 log --oneline main..upstream/main
```

採用を決めたら CS+ を閉じ、親子に未保存の変更がないことを確認します。子の main を上流に合わせ、実験ブランチへ統合します。各行でエラーが出たらそこで止めます。

```powershell
git -C RX-mtkernel_3 switch main
git -C RX-mtkernel_3 pull --ff-only origin main
git -C RX-mtkernel_3 merge --ff-only upstream/main
git -C RX-mtkernel_3 push origin main
git -C RX-mtkernel_3 switch lab/gr-sakura
git -C RX-mtkernel_3 pull --ff-only origin lab/gr-sakura
git -C RX-mtkernel_3 merge main
```

分岐や競合で止まったら `git -C RX-mtkernel_3 status` を確認します。強制 push は避けます。統合後に基準サンプルの回帰確認を行い、子の push、親の記録と push の順で保存します。

## 5. 過去の実験を別フォルダで再現する

節目には親の採用コミットにタグを付けられます。次は将来の例で、タグ名は実験ごとに変えます。

```powershell
git tag -a exp-perf-v1 -m "GR-SAKURA 初回性能測定"
git push origin exp-perf-v1
```

後日、作業中のフォルダをそのままにして、別フォルダに当時の親と子を取得します。

```powershell
git clone --branch exp-perf-v1 --recurse-submodules https://github.com/grace2riku/RX-mtkernel_3_lab.git ../RX-lab-perf-v1
git -C ../RX-lab-perf-v1 submodule status
```

この方法は submodule 導入後の親コミットが対象です。過去の子のコミットも取得できるよう、採用した履歴を Fork に残します。管理対象外の測定ログや当時のツールは別途保管します。
