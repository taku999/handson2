# GitHub Branch Policy 設定記録

## 1. 対象リポジトリ
- Repository: handson2
- Default branch: main
- Policy type: GitHub Rulesets
- Scope: default branch

## 2. Ruleset 設定内容
### 2.1 Target branches
- Include default branch

### 2.2 Pull request rules
- Require a pull request before merging: Enabled
- Require approvals: Enabled
- Required approvals count: 0
- Dismiss stale pull request approvals when new commits are pushed: Enabled
- Require conversation resolution before merging: Enabled

### 2.3 Status checks
- Require status checks to pass before merging: Disabled
- Reason: CI パイプライン未整備のため、VM-04 完了後に有効化予定
- Planned checks: build, test

### 2.4 Bypass list
- Default: Empty
- Policy: 必要時のみ最小限の管理者またはアプリを追加する

## 3. PR テンプレート
- Path: .github/pull_request_template.md
- Included items:
  - 背景
  - 変更内容
  - テスト実施結果
  - 影響範囲
  - ロールバック手順

## 4. 確認結果
- Default branch への直接 push が拒否されることを確認
- 試験用 PR 作成時に PR テンプレートが自動表示されることを確認
- 未解決レビューコメントがある場合にマージできない設定であることを確認
- 必須ステータスチェックは VM-04 後に有効化する方針であることを確認

## 5. 運用メモ
- 個人開発では PR 作成者本人の approval は必須承認数に含まれない
- そのため、PR 経由の変更を強制しつつ、Required approvals count は 0 とする
- レビュー運用が必要になった場合は、共同開発体制へ移行したタイミングで Required approvals count を 1 以上に見直す

## 6. 結果画面

- Rulesets

![alt text](image-2.png)

- PR結果

![alt text](image-1.png)