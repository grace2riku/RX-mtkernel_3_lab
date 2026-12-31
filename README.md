# RX-mtkernel_3_lab

GR-SAKURAを使ってRX対応μT-Kernel 3.0を実験し、将来のRX630移植につなげる作業ディレクトリです。Codexはルートの [AGENTS.md](AGENTS.md) を作業ルールとして使用します。

## 開発を始める

Mac で作業する場合は[macOS のホスト試験](docs/HOST-TESTS.md#macos-のホスト試験)を参照してください。初回設定後は `./scripts/test-host.sh` でオフラインでも実行できます。

[日々の開発手順](docs/WORKFLOW.md) で、CS+ で開く場所、動作確認後の保存、フォーク元の更新を説明します。別 PC への取得や復元は [Git コマンド集](docs/GIT-COMMANDS.md) を参照してください。

```powershell
git clone --recurse-submodules https://github.com/grace2riku/RX-mtkernel_3_lab.git
```

## 現在の状態

この PC では既存サンプルの D2 点滅を E2 Lite と GR-SAKURA で確認しました。GoogleTest＋FFF の最小環境を構築し、共通の LED 制御を Windows（#3）と GR-SAKURA（#4）で確認済みです。別 PC での再現（#5）は未完了です。

- [進捗・確認済み環境](docs/STATUS.md)
- [実験計画と完了条件](docs/PLAN.md)
- [GR-SAKURAの初回動作確認](docs/GR-SAKURA.md)
- [LED の起床処理と CS+ のブレーク手順](docs/LED-DEBUG.md)
- [PC単体テストの設計](docs/HOST-TESTS.md)
- [学習ノート](docs/LEARNING-NOTES.md) — スイッチのチャタリング対策を例に、GoogleTest と FFF のテストを1周期ずつ読み解きます。
- [性能測定・RX630移植](docs/PERFORMANCE-AND-RX630.md)
- [参照資料](docs/REFERENCES.md)

## 環境診断

このディレクトリでWindows PowerShellから実行します。

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\Check-Environment.ps1
```

診断はツールを起動せず、実行ファイルとファイル版、Gitクローンの有無、COMポートを調べます。結果は画面と `artifacts/environment.json` に出力します。標準実行の終了コード0は診断の完了を表し、全環境の準備完了を意味しません。

このPCでは既定のPowerShell実行ポリシーでスクリプト起動が拒否されたため、上記コマンドとVS Codeタスクでは起動する子プロセスだけ `RemoteSigned` を指定します。ユーザー／システムの実行ポリシーは変更しません。

CS+／CC-RXの配置が標準と違う場合は、そのPowerShellセッションだけ環境変数を指定できます。

```powershell
$env:CSPLUS_EXE = 'D:\Renesas\CS+\CC\CubeSuiteW+.exe'
$env:CCRX_BIN = 'D:\Renesas\CS+\CC\CC-RX\V3.08.00\bin'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\scripts\Check-Environment.ps1 -RequireTargetTools
```

`-RequireTargetTools` はGit、CS+、CC-RXコンパイラ・アセンブラ・リンカのファイルが見つからなければ終了コード1にします。ライセンス有効性や実際のビルド可否は次工程で確認します。VS Codeの「タスクの実行」からも診断できます。

## VS Code での起動

Windows の VS Code で `RX-mtkernel_3_lab` をフォルダとして開き、新しい統合ターミナルで `codex` と入力します。直前の会話を再開する場合は `codex resume --last` が使えます。設定を変更する前から開いているターミナルには反映されません。

このフォルダの Windows 用既定ターミナルは `RX lab PowerShell` です。起動時に `codex` を `.vscode/bin/codex.cmd` のエイリアスとして登録します。`(Get-Command codex).Definition` で呼び出し先を確認できます。`codex` はインストール済みの npm 版を使い、作業ルートでステータス行と GitHub 用の権限設定を適用します。起動時に Windows の gh で grace2riku を確認し、環境変数 GH_TOKEN を Codex と子プロセスに引き継ぎます。信頼する作業に限って使用してください。トークンをファイルや永続環境変数に保存しません。別のフォルダや通常の Windows 端末には影響しません。

## GitHub CLI（gh）

Codex 内で `gh api user --jq .login` を実行して `grace2riku` と表示されれば認証は有効です。Git だけを確認する場合は `.\scripts\Check-GitHub.cmd` を実行します。

VS Code の「ターミナル」→「タスクの実行」から「RX lab: gh 認証状態の確認」を実行します。未ログインの場合だけ「RX lab: gh ブラウザログイン」を使い、ブラウザで認証します。「RX lab: gh リポジトリ確認」で対象名と既定ブランチを取得できれば、通常の Windows 環境で gh の API 利用を確認できます。

通常の PowerShell でも次のコマンドで確認できます。

```powershell
gh auth status --hostname github.com
# 未ログインの場合のみ
gh auth login --hostname github.com --git-protocol https --web
gh repo view yuji-katori/RX-mtkernel_3 --json nameWithOwner,defaultBranchRef,url
```

Codex で既定の config.yml にアクセスできない場合、通常の端末での認証状態は Codex から判定できません。バージョン確認には別の設定先を一時指定できます。通常のログインは上記の端末で行い、トークンや hosts.yml を作業フォルダにコピーしないでください。

## 次の工程

[ホスト試験計画](docs/HOST-TESTS.md)の A-1（スイッチのチャタリング [#23](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/23)）から始めます。推奨順は A のホスト単体テスト5例（[#21](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/21)）→ B の μT-Kernel システムコールの偽装6例（[#22](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/22)）→ NT-Shell → 性能調査 → RX630 移植です。[別 PC での LED 試験](docs/LED-REPRODUCTION.md)は並行して進められます。

## リポジトリの構成

このフォルダは実験用のローカルGitリポジトリです。PowerShellで `git status -sb` を実行すると文書・スクリプトの状態が分かります。

上流の履歴と全ファイルを取得済みです。ソース側の状態は `git -C RX-mtkernel_3 status -sb` で確認できます。Codex内でのSchannelエラーを避けるため、子リポジトリと接続テストではGit for WindowsのOpenSSLを使います。

E2 Lite での実機確認結果は [GR-SAKURA の記録](docs/GR-SAKURA.md) を参照してください。
```text
RX-mtkernel_3_lab/
  AGENTS.md
  docs/                 計画、手順、採用した結果
  scripts/              Windows用の補助スクリプト
  artifacts/            ローカルの診断、ビルド、実験ログ
  RX-mtkernel_3/        Fork の submodule（親がコミットを固定）
```

グローバルのCodex設定、承認設定、システムPATHは変更していません。
