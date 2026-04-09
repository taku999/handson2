# ハンズオン手順書

この手順書は、`prompt/create_handson.md` の要件に沿って、人間が実際に作業するための実施ガイドです。

## 1. ゴール

- 入力データから抽出した `[×]` 技術項目を、VM パターンとコンテナパターンで漏れなく実践する。
- VM パターンで作成したアーティファクトをコンテナパターンで再利用する。
- IaC、アプリ実装、テスト、CI/CD、パッケージ、インストルメンテーションまで一連で完了する。

## 2. 事前準備

### 2.1 必要アカウントと権限

- Azure サブスクリプション（Owner または Contributor + User Access Administrator 相当）
- Azure DevOps 組織（Project 作成・Pipelines/Artifacts 設定権限）
- GitHub Organization または Repository 管理権限（Actions, Environments, Secrets 設定権限）

### 2.2 ローカルツール

- `uv`（導入済み）
- Python 3.13 以上（`.venv` 導入済み）
- Azure CLI（`az`）
- Terraform（v1.6 以上推奨）
  - winget install Hashicorp.Terraform
  - インストール確認：terraform -v
- kubectl
  - winget install Kubernetes.kubectl
  - バージョン確認：kubectl version --client
- Helm
  - winget install Helm.Helm
  - バージョン確認：helm version
- Docker
  - winget install Docker.DockerDesktop
  - 再起動後、Docker Desktop を起動
  - 動作確認：docker version
- Git

### 2.3 事前ログイン

```powershell
az login
az account set --subscription <SUBSCRIPTION_ID>
```

必要に応じて Azure DevOps / GitHub CLI もログインしてください。

### 2.4 Azure DevOps プロジェクト作成

Azure DevOps 側の作業は、以下のプロジェクト名で作成して進めます。

- プロジェクト名: `AZ400-handson2`

作成手順:

1. Azure DevOps 組織トップ画面で `New project` を選択する
2. `Project name` に `AZ400-handson2` を入力する
3. `Visibility` はチーム運用方針に合わせて `Private`（推奨）または `Public` を選択する
4. `Version control` は `Git`、`Work item process` は `Agile` を選択する
5. `Create` を押してプロジェクトを作成する
6. 作成後、`Project settings` -> `Teams` / `Iterations` / `Areas` で必要な初期設定を行う
7. `Iterations` / `Areas` でルートパス `AZ400-handson2` が存在することを確認する（CSV インポートで使用）

## 3. 入力データの確認

### 3.1 抽出結果を確認

- 抽出CSV: `note/extracted_tech_items.csv`
- 対応表付き実行結果: `note/handson_execution_result.md`

確認ポイント:

- 抽出件数が 58 件であること
- 対応状況がすべて `対応済み` の計画になっていること

## 4. 実施順序

必ず以下の順序で実施します。

1. VM 構築パターン実行前準備（VM-00）
2. VM 構築パターン（VM-01 から VM-07）
3. コンテナ利用パターン実行前準備（CT-00）
4. コンテナ利用パターン（CT-01 から CT-06）

運用条件:

- VM 構築パターン: 作業項目管理は Azure Boards、ソース管理は GitHub、パイプラインは Azure Pipelines を使用
- コンテナ利用パターン: 作業項目管理は GitHub Issues、ソース管理は GitHub、パイプラインは GitHub Actions を使用

---

## 5. VM 構築パターン（先行）

### VM-00: Azure Boards 取り込みデータ作成とインポート

作業:

- VM 構築パターンで実行する作業内容を、Azure Boards 取り込み用 CSV で作成
- 例: `Title,Work Item Type,State,Assigned To,Iteration Path,Area Path,Tags,Description`
- Azure DevOps の Boards 画面から CSV をインポート

インポート手順:

1. Azure DevOps で対象プロジェクトを開き、`Boards` -> `Work Items` を開く
2. 右上の `...`（More actions）から `Import Work Items` を選択する
3. `handson/templates/azure_boards_vm_import.csv` を指定してアップロードする
  - 本テンプレートは `Iteration Path=AZ400-handson2`、`Area Path=AZ400-handson2` を使用する。環境側の名称が異なる場合は、CSVの値を実在パスに置換してから取り込む
4. フィールドマッピング画面で `Title`, `Work Item Type`, `State` などが正しく対応していることを確認する
  - プレビュー確認後に `Save items` を選択し、作業項目の保存を確定する
5. `Import` を実行し、結果画面でエラーがないことと VM-00 から VM-07 が作成されていることを確認する

完了判定:

- VM 用の作業項目が Azure Boards に一括登録される

成果物例:

- `handson/templates/azure_boards_vm_import.csv`

### VM-01: Azure Boards / Dashboards 整備

作業:

- Azure Boards で Sprint Burndown、Velocity などのウィジェットを追加
- ダッシュボードをチームで閲覧できるよう権限調整

作業手順:

1. `Boards` -> `Sprints` を開き、対象チームに対してバックログアイテムを Sprint に割り当てる
2. `Overview` から `New Dashboard` を作成し、名前を `VM Delivery Dashboard` などに設定する
3. `Edit` から `Sprint Burndown` と `Velocity` ウィジェットを追加し、対象 Team / Iteration を設定する
4. `Boards` -> `Queries` で `Shared Queries` 配下に、ダッシュボード用のクエリを先に作成する
  - クエリ定義例:
    - `VM Tasks`: `Work Item Type=Task` かつ `Area Path Under AZ400-handson2`
    - `VM Open Tasks`: `Work Item Type=Task` かつ `State <> Closed` かつ `Area Path Under AZ400-handson2`
5. 作成したクエリを利用して、`Query Tile` や `Work Item Chart` を追加し、`State` 別の進捗が見えるようにする
  - `Work Item Chart` 設定例: `Shared Queries/VM Tasks` を対象に、`Chart type=Stacked bar`、`Y-axis=State`、`Aggregation=Count` を設定する
  - `Query Tile` 設定例: `Shared Queries/VM Open Tasks` を対象に、タイルに件数を表示する
6. `Dashboard settings` -> `Permissions` でチームメンバーに `View`（必要なら `Edit`）権限を付与する

完了判定:

- ダッシュボードに必要ウィジェットが表示される

成果物例:

- `note/vm/boards-dashboard.md`

### VM-02: GitHub ブランチ保護ポリシー設定

作業:

- GitHub の `main` ブランチに Required reviewers、ステータスチェック必須、直接 push 制限を設定
- PR テンプレートを用意

完了判定:

- ブランチ保護により未レビュー PR がマージ不可

成果物例:

- `note/vm/github-branch-policy.md`

### VM-03: ARM/Bicep で VM とセルフホステッドランナー構築

作業:

- Bicep または ARM で VNet, NSG, VM, 拡張機能（必要時 CSE/DSC）を定義
- VM 上で Azure Pipelines Agent を登録
- Service Connection / PAT / SSH / Variable Group を設定

完了判定:

- Agent Pool に VM ランナーが Online 表示
- パイプラインから接続情報を参照可能

成果物例:

- `infra/vm/main.bicep`
- `note/vm/security-and-connections.md`

### VM-04: Azure Pipelines（マルチステージ + 承認/ゲート）

作業:

- Build/Test/Deploy ステージを YAML 化
- Pre/Post Deployment approvals と gates を設定
- 失敗時のロールバック方針を記述

完了判定:

- 承認待ちステータスと承認後遷移を確認

成果物例:

- `azure-pipelines.yml`

### VM-05: アーティファクトを Azure Artifacts に公開

作業:

- バージョン規約（SemVer など）を定義
- パッケージをフィードへ publish
- アップストリームソース設定

完了判定:

- フィードに該当バージョンが登録される

成果物例:

- `note/vm/package-feed.md`

### VM-06: VM 側デプロイ戦略の実践

作業:

- Blue/Green、Canary、Ring、Rolling、段階的公開、Feature Flag を順に検証
- Azure App Configuration とアプリ設定を連携

完了判定:

- トラフィック比率変更や機能フラグ反映が確認できる

成果物例:

- `note/vm/deployment-strategy.md`
- `src/app/feature-flags.*`

### VM-07: 監視・分析の実装

作業:

- Application Insights, Log Analytics を接続
- KQL クエリ、分散トレース、依存関係、例外追跡を確認
- 必要に応じて Azure Data Explorer 連携

完了判定:

- リクエスト、例外、依存関係、メトリクスの可視化ができる

成果物例:

- `note/observability/kql-queries.kql`

---

## 6. コンテナ利用パターン（後続）

### CT-00: GitHub Issues 取り込みデータ作成とインポート

作業:

- VM 構築パターンで実行する作業内容を、GitHub Issues 取り込み用フォーマットで作成
- 例: `title,body,labels,assignees,milestone`
- GitHub の一括登録手段（API/CLI/テンプレート生成スクリプト）で Issues を投入

完了判定:

- 指定内容の Issues が GitHub 上に一括登録される

成果物例:

- `handson/templates/github_issues_vm_tasks.csv`

### CT-01: Terraform で AKS/ACI/ACR と ACI ランナー構築

作業:

- Terraform で AKS/ACI/ACR を定義
- ACI 上にセルフホステッドランナーを作成

完了判定:

- Terraform apply 成功
- ACI ランナーがジョブ実行可能

成果物例:

- `infra/container/main.tf`

### CT-02: GitHub Actions（Environments + Reusable Workflows）

作業:

- GitHub Issues で作業項目を管理し、Issue と PR をリンク
- Reusable Workflow を作成
- GitHub Environments で承認・保護ルールを設定
- GitHub Apps / GITHUB_TOKEN / GitHub Secrets を設定

完了判定:

- `workflow_call` で共通 CI が実行される
- Environment 承認フローが動作

成果物例:

- `.github/workflows/reusable-ci.yml`
- `.github/workflows/deploy.yml`

### CT-03: kubectl / Helm / ACR Task で配備自動化

作業:

- ACR Task でイメージビルド
- Helm Chart で AKS へデプロイ
- kubectl でロールアウト確認

完了判定:

- Pod/Service/Ingress が正常
- リリース更新が継続可能

成果物例:

- `charts/app/Chart.yaml`

### CT-04: VM 由来アーティファクトの再利用

作業:

- VM パターンで公開したパッケージをフィードから取得
- コンテナビルド/デプロイに組み込み

完了判定:

- コンテナ側パイプラインが VM 成果物依存で成功

成果物例:

- `note/container/artifact-consume.md`

### CT-05: テスト（Load Testing + E2E）

作業:

- Azure Load Testing で JMeter と Locust シナリオを実行
- Playwright で E2E テスト実行

完了判定:

- 負荷試験レポート出力
- E2E 全件成功

成果物例:

- `tests/load/`
- `tests/e2e/playwright.spec.ts`

### CT-06: 可観測性統合

作業:

- コンテナ側にも Application Insights 連携
- Application Map、Dependency、Request/Exception を確認

完了判定:

- VM/コンテナ双方のテレメトリを比較可能

成果物例:

- `note/container/observability.md`

---

## 7. 技術項目の網羅チェック

`note/handson_execution_result.md` の「技術項目対応表」を使って確認します。

チェック手順:

1. `No` ごとに実作業結果を確認する
2. `主な成果物` が実際に存在するか確認する
3. `確認方法` を実施して証跡を残す
4. 全行の `対応状況` を `対応済み` にする

## 8. 最終完了判定

以下を満たせば完了です。

1. 2 パターンとも IaC で再構築可能
2. 2 パターンとも CI/CD 成功
3. コンテナ側が VM 由来アーティファクトを利用
4. インストルメンテーション結果を確認済み
5. 手順書と証跡が再実行可能な形で保管済み
6. 技術項目対応表に `未対応` が 0 件

## 9. 片付け（任意）

```powershell
# 例: Terraform 管理リソース削除
terraform destroy

# 例: RG 単位で削除（注意して実行）
az group delete --name <RESOURCE_GROUP> --yes --no-wait
```

コスト最適化のため、検証後は不要リソースを削除してください。
