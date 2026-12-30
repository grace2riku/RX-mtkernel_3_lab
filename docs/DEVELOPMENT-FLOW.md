# Issue から main 復帰まで

親リポジトリでの作業は原則 1 Issue・1 ブランチ・1 PR とする。[実機作業と子の保存](WORKFLOW.md)も参照。以下の番号 N は親の Issue 番号。調査や質問への回答だけなら起票やブランチ作成は不要。

## 依頼と実行範囲

| 依頼例 | どこまで進めるか |
| --- | --- |
| 現在の開発状況を確認して | 読み取りのみ。ローカルと GitHub の状態、残る条件、次の操作を報告する |
| Issue #N に着手して | 既存 Issue の条件と依存を確認して作業ブランチを準備し、依頼された実装・検証まで進める。準備だけの指定も尊重する |
| 新しい Issue を作って | 重複を調べ、目的・対象外・検証可能な完了条件を記載して起票する |
| Issue #N の完了処理をして | 対象の検証、記録、コミット・プッシュ、PR、マージ、main 復帰、再検証、Issue クローズまで進める |
| Issue #N を着手から完了処理まで進めて | 上記の着手と完了処理を続けて実行する |

「プッシュまで」「PR 作成まで」などの指定を優先する。確認の質問や手順の説明は公開の依頼に含めない。実機書込み・消去、保護設定の変更、ブランチ削除は別の依頼で扱う。

## Codex への依頼

自然な日本語でも、次のように Skill 名を付けてもよい。N を対象番号に置き換える。

- [開始](../.agents/skills/issue-start/SKILL.md)　`$issue-start Issue #N に着手してください`
- [状況確認](../.agents/skills/issue-status/SKILL.md)　`$issue-status Issue #N の進捗を教えてください`
- [完了](../.agents/skills/issue-finish/SKILL.md)　`$issue-finish Issue #N の完了処理をしてください`

親のルートから `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File scripts/Check-DevelopmentState.ps1` でローカルだけを照会できる。Clean は未追跡ファイルも含む。ChildMatches は親 HEAD に記録した版との比較。Branch の追跡情報は最後の取得時点なので、公開先の最新状態は GitHub で照合する。

## GitHub に記録する項目

起票時は[機能追加・改善](../.github/ISSUE_TEMPLATE/feature.yml)、[不具合報告](../.github/ISSUE_TEMPLATE/bug.yml)、[文書・手順書](../.github/ISSUE_TEMPLATE/documentation.yml)から選ぶ。実装後は [PR テンプレート](../.github/pull_request_template.md)を使う。書式は [GitHub の Issue Forms 仕様](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-issue-forms)を参照。

Codex の GitHub 連携や API で作成するときは、送信前に該当するテンプレートを読み、本文を明示的に作る。

- Issue は各入力欄の label を Markdown 見出しにし、必須項目を埋める。完了条件は `- [ ]` のチェックリストとする。前提がなければ関連欄は省略できる。
- PR は見出しとチェック項目を保ち、説明コメントを実際の結果で置き換える。該当しない項目には理由を書く。未検証を合格扱いしない。作成後は番号・本文・対象ブランチを照合する。

## 着手

1. **Issue を確定する。** GitHub 連携で親の open・closed 両方と関連 PR を検索する。番号、目的、前提、対象外、完了条件を確認する。新規作業で起票も依頼されていれば作成する。既に完了した項目を再実行しない。
2. **状態を確認する。** [AGENTS.md](../AGENTS.md) に沿って文書と環境診断を確認し、親子の status、origin、HEAD と親が記録した子の版を照合する。個人の変更を勝手に退避・破棄・混入させない。
3. **最新の main から分岐する。** 親は `種類/issue-N-短い英語名`。種類は feature（機能）、fix（修正）、docs（文書）、chore（保守）を使う。既存の作業ブランチや PR があればその続きから進める。

新規ブランチの例。コマンドは親のルートで1行ずつ実行し、失敗時は次に進まない。fetch 後に main に未公開コミットがあれば先に内容を確認する。

```powershell
git fetch origin
git switch main
git merge --ff-only origin/main
git rev-parse HEAD origin/main
# 2行の SHA が同じことを確認し、番号と名前を対象に置き換える
git switch -c docs/issue-8-development-flow
```

## 実装と完了処理

4. **変更する。** 対象範囲だけを編集する。子を変更する場合は Fork の作業ブランチを確認し、親の main への切替を子に適用しない。
5. **検証して記録する。** 差分検査、変更に対応する検査、[ホスト試験](HOST-TESTS.md)を実行する。試験名・件数・終了コードを確認する。対象の版、条件、結果、未実施を [STATUS.md](STATUS.md) に残す。実機条件を PC の合格で代用しない。
6. **コミットして送る。** 子に変更があれば先に Fork へ push し、取得可能な SHA と親の gitlink を照合する。親で対象ファイルだけを指定してステージし、`git diff --cached --check` と `git diff --cached` を確認する。コミットに Issue 番号を含め、`git push -u origin HEAD` で作業ブランチを送る。親 main へ直接 push しない。
7. **PR を作成する。** 送信先、base が main、head のブランチと SHA、差分を確認する。目的・対象外、結果、未実施、親子の版を記す。関連付けは `Refs #N` とし、統合後の確認前に自動クローズするキーワードを使わない。
8. **マージする。** 必須チェック、レビュー、競合、依頼範囲を確認する。必要な検査が失敗・未完了ならマージしない。検証した head SHA を指定して原則マージコミットを作る。差分が変わったら再確認する。
9. **親を main に戻して再検証する。** マージ成功とマージ SHA を GitHub で確認し、上の fetch から SHA 照合までを実行する。分岐の行は実行しない。`git merge-base --is-ancestor <マージSHA> HEAD` の終了コード 0 を確認し、統合後の main で対象の検査を再実行する。親子の変更と未送信コミットを確認する。
10. **完了条件を照合する。** 全条件に根拠がある場合だけ該当 Issue に PR・マージ SHA・再検証結果を残し、完了として閉じる。親 Issue は別に判定する。現在のブランチ、同期状態、残る差分、未実施事項を報告する。

## 途中で止まったら

- 通信断やタイムアウト後は GitHub 上の Issue、同じ head の PR、マージ状態を読み直す。未反映の操作だけを再開する。マージ済みなら手順9から進める。
- 競合、ローカルの分岐、権限不足、レビュー待ちは理由と再開位置を報告する。強制 push や保護の回避は行わない。
- 統合後に不合格なら Issue を開いたまま、失敗した版・コマンド・結果を残す。修正は最新 main から別の PR で行い、確認後に閉じる。
