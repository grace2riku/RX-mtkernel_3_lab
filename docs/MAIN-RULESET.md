# main の保護設定と検証手順

[Issue #12](https://github.com/grace2riku/RX-mtkernel_3_lab/issues/12) の対象は親の `main` のみ。2026-12-30 に [main-pr-host-tests](https://github.com/grace2riku/RX-mtkernel_3_lab/rules/30898957) を有効化した。[標準開発手順](DEVELOPMENT-FLOW.md) に従い、保護設定の変更は別途依頼を受けて行う。

## 何を防ぐのか

GitHub Rulesets は、指定したブランチを更新するための条件を GitHub 側でまとめて管理する機能。例えば LED 制御を修正して、エラー時にも LED が点灯するようになったとする。GitHub Actions が単体テストの失敗を報告しても、チェックを必須にしていなければ、そのまま main に取り込めてしまう。

変更を main に取り込む流れは次のとおり。

1. 作業ブランチに変更を送り、main に取り込むための申請（プルリクエスト、以下 PR）を作る。main への直接の書き込みは GitHub が拒否する。
2. GitHub Actions が Windows 上で単体テストを実行する。実行中や失敗時は GitHub が取り込み（マージ）を止める。
3. 同じ作業ブランチに修正を送ると再試験が始まる。必須チェックに合格し、ほかの条件も満たせば、自分でマージできる。合格しても自動ではマージされない。

この仕組みで確認できるのは、登録した試験の範囲まで。例えば GR-SAKURA の実際の LED が点灯するかどうかは、引き続き実機で確認する。

## 適用前の状態

親は個人所有の公開リポジトリで、GitHub 連携の権限と所有者の権限はともに admin。公開リポジトリでは GitHub Free でもブランチの Rulesets を使える。[GitHub の利用条件と管理権限](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)

適用前に公開 API で [Rulesets 一覧](https://api.github.com/repos/grace2riku/RX-mtkernel_3_lab/rulesets) と [main に適用中のルール](https://api.github.com/repos/grace2riku/RX-mtkernel_3_lab/rules/branches/main) はいずれも空だった。当時の main は `protected=false` だった。複数の規則が重なると厳しい条件が残るため、既存設定と復旧用の値を控える。

## 単独開発用の設定

[Settings → Rules → Rulesets](https://github.com/grace2riku/RX-mtkernel_3_lab/settings/rules) で `main-pr-host-tests` を開くと、次の設定を確認できる。

| 項目 | 設定と理由 |
| --- | --- |
| 名前・対象 | `main-pr-host-tests`。Include by pattern に `main` のみを指定。作業ブランチへの push は維持する |
| Enforcement status・Bypass list | Active、例外なし。管理者も PR を経由する |
| Require a pull request before merging | 有効、承認 0 件。所有者が自分の PR をマージできるよう、他者の承認を要する項目は無効。既存のマージコミット方式を許可する |
| Require status checks to pass | [ワークフロー](../.github/workflows/windows-host.yml) のジョブ `Windows host tests` を指定。送信元は GitHub Actions。ワークフロー名 `Host tests` と区別する |
| Require branches to be up to date before merging | 有効。main が進んだら作業ブランチに最新 main を取り込み、再試験を待つ |
| Restrict deletions・Block force pushes | 有効。通常の PR 統合を妨げる Restrict updates は無効 |

チェック候補が出ない場合は main 宛て PR でジョブを実行し、実際の名前と送信元を照合してから登録する。ジョブを改名するときも必須チェックの切替を計画する。[GitHub のルール一覧](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)

## 有効化後の検証手順

1. main の適用ルールを再取得し、PR 必須、承認数、チェック名、送信元、最新化要件を照合する。直接 push による試験は行わない。
2. 公開を依頼された検証用の通常 PR で、[KeepsOffOnError](../tests/host/led_test.cpp) の期待値だけを一時的に `-7` から `-8` に変える。競合や Draft など別の阻止要因がない状態で、当該試験の失敗と必須チェックによるマージ不可の表示を確認する。失敗版はマージしない。
3. 同じ PR で期待値を復元し、意図した差分だけが残ることを確認する。新しい head で 4 件合格、必須チェック成功、追加承認なしでマージ可能になることを確認する。
4. ルール URL、PR 番号、各 head SHA、Actions の実行 URL、チェック結果とマージ可否を [STATUS.md](STATUS.md) に記録する。過去の [CI 失敗例](https://github.com/grace2riku/RX-mtkernel_3_lab/actions/runs/52713909556) だけでは保護の動作は判定できない。

## マージできないとき

まず PR の対象、最新 head、main との差、チェック名と送信元、Actions のログを確認する。一時的な障害は再実行し、試験の不具合は PR で修正する。設定ミスなら管理者が対象ルールを編集して元の値に戻す。新設ルール全体を戻す必要がある場合は、変更依頼の範囲を確認して Disabled にし、復旧中は統合を止める。原因と変更前後の値を記録し、修正後は Active に戻して上記の検証を繰り返す。[Rulesets の管理方法](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/managing-rulesets-for-a-repository)
