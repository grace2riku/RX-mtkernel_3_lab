---
name: issue-status
description: 現在の開発状況、Issue の進捗、未コミット差分、PR やマージ状態の確認を依頼されたときに読み取り専用で使う。
---

[親のルール](../../../AGENTS.md) と [標準開発手順](../../../docs/DEVELOPMENT-FLOW.md) を読み、利用者の指示を優先する。

1. 親のルートで `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Check-DevelopmentState.ps1` を実行する。状態照会では診断ログを生成しない。fetch、switch、編集、テスト、投稿は行わない。
2. Branch の追跡情報はローカルの記録。GitHub 連携で該当 Issue と PR の状態、対象ブランチの最新 SHA と比較する。確認できない項目は不明とする。子が未初期化なら親の記録 SHA と区別する。
3. 親子のブランチ・版・差分、同期状態、完了条件の根拠と未確認項目、次の操作を簡潔に返す。認証情報や端末固有のパスを転載しない。
