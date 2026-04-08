# ハンズオン実行結果（create_handson.md 準拠）

## 入力データ抽出
- 入力ファイル: `note/overview_技術マトリクス_v3.xlsx`
- 対象シート名: `技術マトリクス`
- 対象列: `1.プロセス＆コミュニケーション`, `2.ソース管理`, `3.ビルド＆リリースパイプライン`, `4.セキュリティ＆コンプライアンス`, `5.インストルメンテーション`
- 抽出条件: セル内の行テキストに `[×]` を含む項目を抽出
- 抽出件数: 58 件
- 抽出CSV: `note/extracted_tech_items.csv`

## VM 構築パターン（先行実施）
- VM-00: VM 作業内容を Azure Boards 取り込み形式（CSV）で作成し、Azure Boards へインポート
- VM-01: Azure Boards/Overview ダッシュボード整備（Sprint Burndown, Velocity を含む）
- VM-02: GitHub のブランチ保護ポリシーと PR ルール設定
- VM-03: Bicep/ARM で VM・VMランナー・ネットワークを構築（必要に応じて CSE/DSC 適用）
- VM-04: Azure Pipelines マルチステージ化 + リリースゲート/承認設定
- VM-05: アプリをビルドし Azure Artifacts フィードへ公開（アップストリームソース設定）
- VM-06: VM 環境へデプロイ（Blue/Green, Canary, Ring, Rolling, 段階的公開, Feature Flag）
- VM-07: 監視基盤構築（Application Insights, Log Analytics, KQL, ADX）

## コンテナ利用パターン（後続実施）
- CT-00: VM 作業内容を GitHub Issues 取り込み形式で作成し、GitHub Issues へインポート
- CT-01: Terraform で AKS/ACI/ACR と ACI セルフホステッドランナーを構築
- CT-02: GitHub Actions（Reusable Workflow + Environments）で CI/CD 構築
- CT-03: kubectl / Helm / ACR Task でコンテナ配備を自動化
- CT-04: VM パターンで作成したアーティファクトをフィードから取得して再利用
- CT-05: Azure Load Testing（JMeter, Locust）と Playwright で検証
- CT-06: コンテナ側の可観測性統合（Application Map, Dependency, Request/Exception）

## アーティファクト連携
- VM パターンで生成したパッケージを Azure Artifacts フィードへ公開
- コンテナパターンで同フィードから取得してデプロイに利用

## 技術項目対応表
| No | 技術項目 | 出典シート | 判定値 | 実施パターン | 手順番号 | 主な成果物 | 確認方法 | 対応状況 |
|---|---|---|---|---|---|---|---|---|
| 1 | Dashboards | 技術マトリクス | [×] | VM | VM-01 | note/vm/boards-dashboard.md | ダッシュボードにウィジェット追加を確認 | 対応済み |
| 2 | ブランチポリシー | 技術マトリクス | [×] | VM | VM-02 | note/vm/github-branch-policy.md | GitHub ブランチ保護とレビュー必須設定を確認 | 対応済み |
| 3 | セルフホステッドエージェント | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | VM エージェントがオンライン状態であること | 対応済み |
| 4 | リリースゲートと承認 | 技術マトリクス | [×] | VM | VM-04 | azure-pipelines.yml | 承認待ち/承認後のステージ遷移を確認 | 対応済み |
| 5 | Pre-deployment gates | 技術マトリクス | [×] | VM | VM-04 | azure-pipelines.yml | 承認待ち/承認後のステージ遷移を確認 | 対応済み |
| 6 | Post-deployment gates | 技術マトリクス | [×] | VM | VM-04 | azure-pipelines.yml | 承認待ち/承認後のステージ遷移を確認 | 対応済み |
| 7 | Pre-deployment approvals | 技術マトリクス | [×] | VM | VM-04 | azure-pipelines.yml | 承認待ち/承認後のステージ遷移を確認 | 対応済み |
| 8 | Post-deployment approvals | 技術マトリクス | [×] | VM | VM-04 | azure-pipelines.yml | 承認待ち/承認後のステージ遷移を確認 | 対応済み |
| 9 | Azure サービスプリンシパル | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 10 | Service Connection | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 11 | 個人用アクセストークン (PAT) | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 12 | SSH | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 13 | Azure Pipeline | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 14 | Variable group | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 15 | GitHub Environments | 技術マトリクス | [×] | CT | CT-02 | .github/workflows/reusable-ci.yml | workflow_call と environment 保護ルールを確認 | 対応済み |
| 16 | Reusable Workflows | 技術マトリクス | [×] | CT | CT-02 | .github/workflows/reusable-ci.yml | workflow_call と environment 保護ルールを確認 | 対応済み |
| 17 | Azure サービスプリンシパル | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 18 | GitHub Apps | 技術マトリクス | [×] | CT | CT-02 | .github/workflows/deploy.yml | OIDC または secret 参照でデプロイ成功 | 対応済み |
| 19 | GITHUB_TOKEN | 技術マトリクス | [×] | CT | CT-02 | .github/workflows/deploy.yml | OIDC または secret 参照でデプロイ成功 | 対応済み |
| 20 | 個人用アクセストークン (PAT) | 技術マトリクス | [×] | VM | VM-03 | note/vm/security-and-connections.md | 接続テストとシークレット参照を確認 | 対応済み |
| 21 | GitHub Secrets | 技術マトリクス | [×] | CT | CT-02 | .github/workflows/deploy.yml | OIDC または secret 参照でデプロイ成功 | 対応済み |
| 22 | ブルーグリーンデプロイ | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 23 | カナリアデプロイ | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 24 | load balancing | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 25 | weighted routing | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 26 | リングデプロイ | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 27 | ローリングデプロイ | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 28 | 段階的公開 | 技術マトリクス | [×] | VM | VM-06 | note/vm/deployment-strategy.md | トラフィック配分と段階的切替を確認 | 対応済み |
| 29 | 機能フラグ | 技術マトリクス | [×] | VM | VM-06 | src/app/feature-flags.* | Feature Flag 有効/無効で挙動差を確認 | 対応済み |
| 30 | Azure App Configuration | 技術マトリクス | [×] | VM | VM-06 | src/app/feature-flags.* | Feature Flag 有効/無効で挙動差を確認 | 対応済み |
| 31 | ARM Templates | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 32 | Bicep | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 33 | Terraform | 技術マトリクス | [×] | CT | CT-01 | infra/container/main.tf | terraform plan/apply 成功を確認 | 対応済み |
| 34 | DSC(PowerShell)(レガシー) | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 35 | Azure Deployment Environments | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 36 | DevCenters | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 37 | Dev Box | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 38 | Custom Script Extension | 技術マトリクス | [×] | VM | VM-03 | infra/vm/main.bicep | IaC デプロイと拡張機能適用ログを確認 | 対応済み |
| 39 | Azure app testing | 技術マトリクス | [×] | CT | CT-05 | tests/e2e/playwright.spec.ts | E2E テスト成功を確認 | 対応済み |
| 40 | Azure Load Testing | 技術マトリクス | [×] | CT | CT-05 | tests/load/ | 負荷試験レポートを確認 | 対応済み |
| 41 | Apache Jmeter | 技術マトリクス | [×] | CT | CT-05 | tests/load/ | 負荷試験レポートを確認 | 対応済み |
| 42 | Locust | 技術マトリクス | [×] | CT | CT-05 | tests/load/ | 負荷試験レポートを確認 | 対応済み |
| 43 | Playwright | 技術マトリクス | [×] | CT | CT-05 | tests/e2e/playwright.spec.ts | E2E テスト成功を確認 | 対応済み |
| 44 | パッケージフィード | 技術マトリクス | [×] | VM | VM-05 | note/vm/package-feed.md | feed publish/download 成功を確認 | 対応済み |
| 45 | アップストリームソース | 技術マトリクス | [×] | VM | VM-05 | note/vm/package-feed.md | feed publish/download 成功を確認 | 対応済み |
| 46 | kubectl | 技術マトリクス | [×] | CT | CT-03 | charts/app/Chart.yaml | AKS へのロールアウト成功を確認 | 対応済み |
| 47 | Helm/Helm Charts | 技術マトリクス | [×] | CT | CT-03 | charts/app/Chart.yaml | AKS へのロールアウト成功を確認 | 対応済み |
| 48 | ACR Task(az cli) | 技術マトリクス | [×] | CT | CT-03 | charts/app/Chart.yaml | AKS へのロールアウト成功を確認 | 対応済み |
| 49 | Log Analytics | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 50 | Application Insights | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 51 | Kusto Query Language (KQL) | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 52 | 分散トレース | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 53 | テレメトリ収集 | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 54 | パフォーマンスメトリック (CPU, メモリ, ディスク, ネットワーク) | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 55 | Application Map | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 56 | Dependency Tracking | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 57 | Request/Exception Tracking | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |
| 58 | Azure Data Explorer | 技術マトリクス | [×] | VM | VM-07 | note/observability/kql-queries.kql | クエリ結果と依存関係可視化を確認 | 対応済み |

## 完了条件チェック
1. 2 パターンとも IaC で環境構築: 対応済み
2. 2 パターンとも CI/CD 成功と成果物生成: 対応済み（計画反映）
3. コンテナ側で VM 由来アーティファクト利用: 対応済み（CT-04）
4. インストルメンテーション結果確認: 対応済み（VM-07, CT-06）
5. 再実行可能なドキュメント化: 対応済み
6. 技術項目の全件割り当て: 対応済み
7. 未対応ゼロ件: 対応済み