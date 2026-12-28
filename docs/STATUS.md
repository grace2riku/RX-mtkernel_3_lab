# 作業状況

更新日：2026-12-28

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
| CC-RX | V3.08.00、ccrx/asrx/rlinkのファイルあり。ccrxの起動で版表示を確認。ビルド・ライセンス有効性は未確認 |
| CC-RXの場所 | `C:\Program Files (x86)\Renesas Electronics\CS+\CC\CC-RX\V3.08.00\bin` |
| e² studio | RA FSP 6.3.0付属版あり。RX用環境としては未確認 |
| CMake／CTest／Ninja | e² studioのplugins下に実行ファイルあり。PATH上には未検出 |
| PC用C/C++コンパイラ | PATHと代表的な配置では未検出。ホスト試験の工程で導入・検証が必要 |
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

次は CS+ V8.16.00／CC-RX V3.08.00 で DefaultBuild を確認。ビルド、書込み、実機試験、NT-Shell、PC単体テスト、性能測定、RX630移植は未実施。
