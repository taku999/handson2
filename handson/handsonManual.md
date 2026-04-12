# ハンズオン手順書

この手順書は、`prompt/create_handson.md` の要件に沿って、人間が実際に作業するための実施ガイドです。

## 1. ゴール

- 入力データから抽出した `[×]` 技術項目を、VM パターンとコンテナパターンで漏れなく実践する。
- VM パターンで作成したアーティファクトをコンテナパターンで再利用する。
- IaC、アプリ実装、テスト、CI/CD、パッケージ、インストルメンテーションまで一連で完了する。

## 2. 事前準備

### 2.0 GitHub リポジトリの公開設定について

本ハンズオンの VM-02 では、GitHub の **Rulesets**（ブランチ保護ポリシー）を使用します。

Rulesets は GitHub Free プランでは**パブリックリポジトリにのみ適用**できます。
プライベートリポジトリで Rulesets を使用するには GitHub Pro 以上へのアップグレードが必要です。

本ハンズオンでは GitHub Free プランを使用するため、**リポジトリをパブリックに設定**して進めます。

> **注意**: リポジトリを公開にする前に、機密情報（トークン、パスワード、秘密鍵など）がコミットに含まれていないことを必ず確認してください。

リポジトリの公開手順:

1. GitHub リポジトリの `Settings` を開く
2. ページ最下部の `Danger Zone` セクションへスクロールする
3. `Change repository visibility` -> `Change to public` を選択する
4. 確認ダイアログにリポジトリ名を入力して実行する

公開後は VM-02 の Rulesets 設定に進んでください。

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

- VM 構築パターンで実行する作業内容を、親 `User Story` と子 `Task` を意識して Azure Boards 取り込み用 CSV で作成
- 例: `Title,Work Item Type,State,Assigned To,Iteration Path,Area Path,Tags,Description`
- Azure DevOps の Boards 画面から CSV をインポート

インポート手順:

1. Azure DevOps で対象プロジェクトを開き、`Boards` -> `Work Items` を開く
2. 右上の `...`（More actions）から `Import Work Items` を選択する
3. `handson/templates/azure_boards_vm_import.csv` を指定してアップロードする
  - 本テンプレートは `Iteration Path=AZ400-handson2`、`Area Path=AZ400-handson2` を使用する。環境側の名称が異なる場合は、CSVの値を実在パスに置換してから取り込む
4. フィールドマッピング画面で `Title`, `Work Item Type`, `State` などが正しく対応していることを確認する
  - プレビュー確認後に `Save items` を選択し、作業項目の保存を確定する
5. `Import` を実行し、結果画面でエラーがないことと、Delivery Plan に載せる親 `User Story` と、その配下で管理する `Task` が作成されていることを確認する
6. 必要に応じて各 `Task` を対応する親 `User Story` に関連付け、親子関係が Azure Boards 上で確認できるようにする
  - 本ハンズオンでは `Agile` プロセスを使用するため、Delivery Plan に表示する親項目は `User Story` とし、詳細作業は子 `Task` で管理する
7. `Boards` -> `Sprints` を開き、親 `User Story` と必要な子 `Task` を対象 Sprint に割り当てる
  - 必要に応じて `Project settings` -> `Boards` -> `Iterations` で Sprint を事前作成し、対象チームに割り当ててから移動する
8. `Boards` -> `Delivery Plans`（または `Plans`）でプランを作成し、`Project=AZ400-handson2`、`Team=AZ400-handson2 Team` を選択したうえで、`Backlog` に `Stories` または `User Stories` 相当のレベルを設定する
  - `Add team` で対象チームの行を追加したあと、`Backlog` が未選択だとプランを作成できないため、親 `User Story` を表示できる backlog を必ず選択する
  - `Field criteria` ではまず `Work Item Type = User Story` を設定し、必要に応じて `Area Path Under AZ400-handson2` や `Tags Contains VM` を追加して、表示対象を今回の VM 用親作業項目に絞り込む
  - `Create` 後、対象期間内に親 `User Story` が表示され、その配下の詳細作業は Boards / Sprint 画面で子 `Task` として追跡できることを確認する

完了判定:

- VM 用の作業項目が Azure Boards に一括登録される
- 親 `User Story` と子 `Task` の関係で作業項目を管理できる
- 取り込み後の作業項目が Sprint と Delivery Plan に反映される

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
    - `VM Stories`: `Work Item Type=User Story` かつ `Area Path Under AZ400-handson2`
    - `VM Tasks`: `Work Item Type=Task` かつ `Area Path Under AZ400-handson2`
    - `VM Open Tasks`: `Work Item Type=Task` かつ `State <> Closed` かつ `Area Path Under AZ400-handson2`
5. 作成したクエリを利用して、`Query Tile` や `Work Item Chart` を追加し、`State` 別の進捗が見えるようにする
  - `Work Item Chart` 設定例: `Shared Queries/VM Stories` を対象に、`Chart type=Stacked bar`、`Y-axis=State`、`Aggregation=Count` を設定する
  - `Query Tile` 設定例: `Shared Queries/VM Open Tasks` を対象に、タイルに件数を表示する
6. `Dashboard settings` -> `Permissions` でチームメンバーに `View`（必要なら `Edit`）権限を付与する

完了判定:

- ダッシュボードに必要ウィジェットが表示される

成果物例:

- `note/vm/boards-dashboard.md`

### VM-02: GitHub ブランチ保護ポリシー設定

作業:

- GitHub のデフォルトブランチ（通常は `main`）に Required reviewers、ステータスチェック必須、直接 push 制限を設定
- PR テンプレートを用意

作業手順:

1. GitHub リポジトリの `Settings` -> `Rules` -> `Rulesets` を開き、`New ruleset` -> `New branch ruleset` を選択する
2. `Target branches` セクションで `Add a target` を選択し、`Include default branch`（または `Include by pattern` で `main`）を設定して、以下を有効化する
  - `Require a pull request before merging`
  - `Require approvals` を使用する場合は、個人開発では PR 作成者本人の承認を必須件数として数えられないため、最小承認者数は `0` 人とする
  - `Dismiss stale pull request approvals when new commits are pushed`（推奨）
3. `Require status checks to pass before merging` の扱いについて
  - CI パイプライン（Azure Pipelines / GitHub Actions）が**未整備の段階**では、このルールを有効化するとステータスチェック名が空になりエラーになる
  - エラー内容: `Required status checks cannot be empty. Please add at least one status check or disable the rule.`
  - **対処**: VM-04 で CI を構築してチェック名が確定するまでは、このルールを**無効のまま保存**する
  - CI 整備後に Ruleset を編集し、実際に使用するチェック名（例: `build`, `test`）を追加して有効化する
4. `Bypass list` は原則空にする（または最小限の管理者/アプリのみに限定する）ことで、保護ルールの回避を防止する
5. `Require conversation resolution before merging` を有効化し、未解決レビューコメントが残っている PR のマージを禁止する
6. リポジトリ直下に `.github/pull_request_template.md` を作成し、背景・変更内容・確認項目（テスト実施、影響範囲、ロールバック手順など）を記載する
7. テンプレートが自動表示されることを確認するため、試験用ブランチを作成して PR を起票し、本文の初期値を確認する
  1. ローカルで試験用ブランチを作成してプッシュする
     ```powershell
     git checkout -b test/pr-template-check
     git commit --allow-empty -m "test: PR テンプレート確認用コミット"
     git push origin test/pr-template-check
     ```
  2. GitHub リポジトリのトップページで表示される `Compare & pull request` バナーをクリックする（または `Pull requests` -> `New pull request` から `base: main` ← `compare: test/pr-template-check` を選択する）
  3. PR 本文欄に `.github/pull_request_template.md` の内容が自動挿入されていることを確認する
  4. テンプレートが表示されていれば確認完了。PR はそのままクローズする（`Close pull request`）
  5. 試験用ブランチをローカルおよびリモートから削除する
     ```powershell
     git checkout main
     git branch -d test/pr-template-check
     git push origin --delete test/pr-template-check
     ```
8. PR 未作成時のデフォルトブランチへの直接 push 拒否、および必須ステータスチェック有効化後に未完了のままではマージできないことをそれぞれ確認する

完了判定:

- ブランチ保護によりデフォルトブランチへの直接 push が禁止され、PR 経由で変更される

成果物例:

- `note/vm/github-branch-policy.md`

### VM-03: ARM/Bicep で VM とセルフホステッドランナー構築

作業:

- Bicep または ARM で VNet, NSG, VM, 拡張機能（必要時 CSE/DSC）を定義
- VM 上で Azure Pipelines Agent を登録
- Service Connection / PAT / SSH / Variable Group を設定
- GitHub Actions から Azure へ OIDC 認証で安全にログインできるようにする

作業手順:

1. 事前にローカル PC で行う準備
   - `infra/vm/main.bicep`（または ARM テンプレート）を作成し、`vnet/subnet`、`nsg`、`vm`、`publicIp`（必要時）を定義する
   - NSG では管理用途の許可元を最小化し、`22`（Linux）または `3389`（Windows）を限定開放する。アプリ公開不要なら受信 `80/443` は開けない
   - VM の初期構成として **Custom Script Extension (CSE)** で依存ツール（`az`、`git`、`jq` など）をインストールする
     - CSE は VM デプロイ後に Azure 拡張機能として実行されるため、cloud-init と異なり **デプロイ後の任意タイミングで再実行・更新が可能**。AZ-400 試験範囲の「VM 拡張機能」に相当する
     - Bicep で CSE リソースを条件付き定義し、GitHub Actions がパラメータ（`enableCustomScriptExtension`、`customScriptCommandToExecute`）を渡してオンオフを制御する構成にする
     - セットアップスクリプトはリポジトリ内の `scripts/vm-setup.sh` として管理し、変更履歴を Git で追跡できるようにする
     - `Custom Script Extension` のインストール例（`customScriptCommandToExecute` として渡す値）:
       ```bash
       apt-get update -y && \
       apt-get install -y curl git jq unzip ca-certificates && \
       curl -sL https://aka.ms/InstallAzureCLIDeb | bash
       ```
     - 上記コマンドは GitHub Actions の `custom_script_command` 入力として渡され、Bicep パラメータ `customScriptCommandToExecute` を介して CSE が VM 内で実行する
   - 事前に `infra/vm/main.bicepparam` の `adminPublicKey` と `adminSourcePrefix` を実値へ更新する
   - Bicep 構文をローカルで検証する
     ```powershell
     az bicep build --file infra/vm/main.bicep
     ```

2. その後、Azure に az で行う準備
   - GitHub Actions の OIDC 認証は、`az-cli/setup-oidc.ps1` を使って構成する（初回のみ実行）
   - 先にデプロイ先リソースグループを作成する（未作成の場合）
     ```powershell
     az group create --name <RESOURCE_GROUP> --location japaneast
     ```
   - 次に bootstrap スクリプトを実行する
     ```powershell
     ./az-cli/setup-oidc.ps1 `
       -RepoOwner <ORG> `
       -RepoName <REPO> `
       -BranchName main `
       -ResourceGroup <RESOURCE_GROUP> `
       -RegisterGitHubSecrets `
       -GitHubRepo <ORG>/<REPO>
     ```
   - このスクリプトは以下を一括で実施する
     - Entra ID のアプリ登録（Service Principal 作成を含む）
     - Federated Credential の作成（`Issuer=https://token.actions.githubusercontent.com`、`Audience=api://AzureADTokenExchange`）
     - Resource Group スコープの RBAC 付与（`Contributor`）
     - GitHub Actions Secrets の登録（`AZURE_CLIENT_ID`、`AZURE_TENANT_ID`、`AZURE_SUBSCRIPTION_ID`、`VM_ADMIN_PUBLIC_KEY`）
   - 補足: Environment を Subject に使う場合は `-UseEnvironment -EnvironmentName <ENV_NAME>` を指定する
   - What-If で差分を確認してからデプロイする
     ```powershell
     az deployment group what-if `
       --resource-group <RESOURCE_GROUP> `
       --template-file infra/vm/main.bicep `
       --parameters infra/vm/main.bicepparam

     az deployment group create `
       --resource-group <RESOURCE_GROUP> `
       --template-file infra/vm/main.bicep `
       --parameters infra/vm/main.bicepparam
     ```
   - VM 作成結果を確認する
     ```powershell
     az vm show `
       --resource-group <RESOURCE_GROUP> `
       --name <VM_NAME> `
       --show-details `
       --query "{powerState:powerState, privateIps:privateIps, publicIps:publicIps}" -o table
     ```
   - VM 内コマンドで依存ツール導入結果を確認する
     ```powershell
     az vm run-command invoke `
       --resource-group <RESOURCE_GROUP> `
       --name <VM_NAME> `
       --command-id RunShellScript `
       --scripts "az version" "git --version" "jq --version"
     ```

3. その後、GitHub に CLI で行う準備
   - `setup-oidc.ps1` を `-RegisterGitHubSecrets` 付きで実行した場合、GitHub Secrets 登録は完了済み
   - `-RegisterGitHubSecrets` を付けなかった場合のみ、GitHub 側で Secrets を手動登録する
     - `AZURE_CLIENT_ID`
     - `AZURE_TENANT_ID`
     - `AZURE_SUBSCRIPTION_ID`
     - `VM_ADMIN_PUBLIC_KEY`
   - Federated Credential の `Subject` と、実際に実行するリポジトリ/ブランチ/Environment が一致していることを確認する
     - 失敗時は `Subject` 一致（repo/branch/大文字小文字）と Secrets 名を優先確認する

4. その後、GitHub Actions で行う
   - Workflow 側で `permissions` に `id-token: write` と `contents: read` を設定し、`azure/login` で上記 Secrets を指定する
   - 手動実行でログイン後に `az account show` が成功することを確認する
   - 失敗時は `id-token: write`、Azure 側 RBAC、Secrets 名を優先確認する
   - Azure DevOps の `Project settings` -> `Agent pools` で新規プールを作成し、対象 VM 上でエージェント登録スクリプト（`config.sh` / `config.cmd`）を実行する
   - エージェントサービスを永続化して起動し、`Agent pools` 画面で `Online` 状態になることを確認する
   - `Project settings` -> `Service connections` で Azure 接続を作成し、最小権限のサービスプリンシパルを割り当てる
   - `Library` で Variable Group を作成し、PAT・SSH鍵・サブスクリプションIDなどを登録する。機密値は `secret` 化し、必要なパイプラインのみにアクセス許可する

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

作業手順:

1. ルートに `azure-pipelines.yml` を作成し、`trigger/pr`、`pool`、`variables` を定義したうえで `Build`、`Test`、`Deploy` の3ステージを分離する
2. Build ステージで依存解決、静的解析、成果物作成を実行し、`PublishBuildArtifacts` または `PublishPipelineArtifact` で出力を保存する
3. Test ステージで単体テストを実行し、`PublishTestResults` で結果を可視化する。失敗時は Deploy へ進まない条件にする
4. Azure DevOps の `Pipelines` -> `Environments` で `dev/stg/prod` 環境を作成し、必要に応じて VM リソースを紐付ける
5. 各環境の `Approvals and checks` で Pre-deployment approvals（承認者）と gates（例: REST API, Business hours, Query work items）を設定する
6. Deploy ステージを環境単位の `deployment job` として定義し、`strategy`（runOnce など）を明示する
7. Post-deployment の確認ジョブ（ヘルスチェック、スモークテスト）を追加し、失敗時に自動停止またはロールバック分岐へ遷移させる
8. ロールバック手順を手順書に明記し、直前の安定版アーティファクト再デプロイ手順を実行可能な形で残す

完了判定:

- 承認待ちステータスと承認後遷移を確認

成果物例:

- `azure-pipelines.yml`

### VM-05: アーティファクトを Azure Artifacts に公開

作業:

- バージョン規約（SemVer など）を定義
- パッケージをフィードへ publish
- アップストリームソース設定

作業手順:

1. 対象成果物（例: Python wheel、npm package、NuGet package）ごとにバージョン規約を定義し、`MAJOR.MINOR.PATCH` の採番ルールを文書化する
2. Azure DevOps の `Artifacts` でフィード（例: `handson-feed`）を作成し、Scope（Project/Organization）とアクセス権を設定する
3. パイプラインから publish できるよう、必要な認証設定（`pip/npm/nuget` の feed 接続設定）を組み込む
4. Build ステージでパッケージを生成し、タグまたはリリース番号と整合するバージョンを付与する
5. `twine`、`npm publish`、`nuget push` など対象エコシステムのコマンドで Azure Artifacts フィードへ公開する
6. フィード画面でパッケージ名、バージョン、発行日時、発行元パイプラインを確認する
7. アップストリームソース（例: npmjs、PyPI、NuGet.org）を有効化し、キャッシュポリシーと利用範囲を設定する
8. 別ジョブまたはローカル検証で当該フィードから install/restore し、再利用可能であることを確認する

完了判定:

- フィードに該当バージョンが登録される

成果物例:

- `note/vm/package-feed.md`

### VM-06: VM 側デプロイ戦略の実践

作業:

- Blue/Green、Canary、Ring、Rolling、段階的公開、Feature Flag を順に検証
- Azure App Configuration とアプリ設定を連携

作業手順:

1. 検証対象環境を分離し、`blue` と `green` の2系統を用意して同一バージョン比較ができる状態を作る
2. Blue/Green では新バージョンを非稼働側に展開し、ヘルスチェック後にルーティングを切り替える。切戻し条件も事前定義する
3. Canary ではトラフィック分割（例: 5% -> 20% -> 50% -> 100%）を段階適用し、各段階でエラー率・レイテンシ閾値を満たすか判定する
4. Ring デプロイは利用者グループまたは環境リング（internal -> pilot -> broad）を定義し、リングごとに承認と観測を実施する
5. Rolling ではインスタンス単位に順次更新し、同時更新率（max unavailable / max surge 相当）を制御して可用性低下を防ぐ
6. Azure App Configuration を作成し、接続情報をアプリへ設定して Feature Flag を集中管理する
7. 主要機能をフラグ化し、`off` でデプロイ -> 一部ユーザーのみ `on` -> 全体 `on` の順で段階公開を検証する
8. 各戦略の結果（開始時刻、閾値、判定、切戻し有無）を `note/vm/deployment-strategy.md` に記録する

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

作業手順:

1. Application Insights と Log Analytics Workspace を作成し、対象アプリの接続文字列を設定する
2. アプリに OpenTelemetry または Application Insights SDK を組み込み、`request`、`dependency`、`exception`、`custom event` を送信する
3. デプロイ後に疎通トラフィックを流し、`Transaction search` と `Application Map` で依存関係と呼び出し経路を確認する
4. `Failures` と `Performance` 画面で例外発生率、応答時間、上位失敗操作を確認し、しきい値超過時のアラートを設定する
5. Log Analytics で KQL クエリ（リクエスト集計、例外相関、依存先遅延）を保存し、ダッシュボードまたは Workbook に可視化する
6. 分散トレースで `operation_Id` を軸にフロントからバックエンドまでの相関が追えることを確認する
7. 必要に応じて診断ログを Azure Data Explorer へ連携し、長期分析または高頻度クエリのワークロードを分離する
8. 検証で使用した KQL と確認結果を `note/observability/kql-queries.kql` および運用メモに反映する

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

作業手順:

1. `infra/container/main.tf` を作成し、`azurerm` プロバイダ設定、`resource_group`、`acr`、`aks`、`aci` の各リソースを定義する
2. 状態管理用に `backend`（例: Azure Storage）を設定し、`terraform init` 実行前に state の保存先を準備する
3. AKS は最小ノード数とオートスケール範囲、ネットワーク方式、RBAC 有効化を明示し、運用条件に合う既定値を設定する
4. ACR は SKU と管理者設定を方針に合わせて定義し、AKS から pull できるよう `AcrPull` 権限をマネージドIDへ付与する
5. ACI には GitHub self-hosted runner コンテナを定義し、ランナー登録トークンは Key Vault または環境変数シークレットで注入する
6. `terraform fmt`、`terraform validate`、`terraform plan` で差分確認後に `terraform apply` を実行する
7. GitHub の `Settings` -> `Actions` -> `Runners` で ACI ランナーが `Online` になることを確認する
8. サンプルワークフローを実行し、当該ランナー上でジョブが開始されることと ACR/AKS へのアクセス権が有効であることを確認する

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

作業手順:

1. GitHub Issues を作成し、ブランチ名と PR 本文に `Closes #<issue-number>` を記載して Issue-PR 連携を有効にする
2. `.github/workflows/reusable-ci.yml` を `workflow_call` トリガーで作成し、lint/test/build を入力パラメータ化して共通化する
3. 呼び出し側の `.github/workflows/deploy.yml` から reusable workflow を参照し、`needs` で実行順序を制御する
4. `Environment`（例: `staging`、`production`）を作成し、Required reviewers、wait timer、デプロイ対象ブランチ制限を設定する
5. `GITHUB_TOKEN` の権限を最小化し、必要な権限（`contents: read`、`packages: write` など）のみ明示する
6. クラウド認証情報や接続文字列は `Repository secrets` または `Environment secrets` に登録し、用途ごとに分離する
7. GitHub App を利用する場合は App の権限スコープとインストール先を最小化し、Actions からトークン取得して利用する
8. PR作成から CI 実行、Environment 承認待ち、承認後デプロイ完了までの一連フローを検証する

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

作業手順:

1. ACR にビルドコンテキストと Dockerfile を用意し、`az acr task create` でイメージビルド用タスクを定義する
2. タスクのトリガー（手動、ソース更新、ベースイメージ更新）を設定し、タグ規則（例: commit SHA + semver）を統一する
3. `az acr task run` でビルドを実行し、対象リポジトリにイメージが push されることを確認する
4. `charts/app/` に Helm Chart を整備し、`values.yaml` でイメージ名、タグ、レプリカ数、リソース制限を外部化する
5. `helm upgrade --install` で AKS へデプロイし、必要に応じて namespace を分離して環境ごとの差異を管理する
6. `kubectl get pods,svc,ingress` と `kubectl describe` で起動状態、公開設定、イベントを確認する
7. `kubectl rollout status deployment/<name>` でロールアウト完了を確認し、異常時は `kubectl rollout undo` で切戻しできることを確認する
8. CI/CD に ACR Task 実行から Helm 配備までを組み込み、リリースごとに再現可能な配備手順として固定化する

完了判定:

- Pod/Service/Ingress が正常
- リリース更新が継続可能

成果物例:

- `charts/app/Chart.yaml`

### CT-04: VM 由来アーティファクトの再利用

作業:

- VM パターンで公開したパッケージをフィードから取得
- コンテナビルド/デプロイに組み込み

作業手順:

1. VM 側で公開済みのパッケージ名とバージョンを特定し、依存関係に固定バージョンまたは許容レンジを定義する
2. コンテナ側ビルド環境に Azure Artifacts 認証設定を追加し、`pip/npm/nuget` がフィード参照できるようにする
3. Dockerfile またはビルドスクリプトで Azure Artifacts フィードを参照する設定（`pip.conf`、`.npmrc`、`nuget.config`）を組み込む
4. ビルド時に VM 由来アーティファクトを取得してアプリへ組み込み、依存解決ログを保存する
5. 取得したアーティファクトのバージョンとハッシュを記録し、意図しない更新が入らないようにロックする
6. コンテナイメージをビルドしてテストし、VM 側成果物が機能的に利用されていることを確認する
7. デプロイ後に依存機能の動作確認を行い、未取得時に失敗すること（依存性チェック）もあわせて検証する
8. 再利用した成果物情報と設定手順を `note/container/artifact-consume.md` に記録する

完了判定:

- コンテナ側パイプラインが VM 成果物依存で成功

成果物例:

- `note/container/artifact-consume.md`

### CT-05: テスト（Load Testing + E2E）

作業:

- Azure Load Testing で JMeter と Locust シナリオを実行
- Playwright で E2E テスト実行

作業手順:

1. 負荷試験の目的値（同時ユーザー数、目標レスポンスタイム、許容エラー率）を定義し、判定基準を先に決める
2. JMeter シナリオ（`.jmx`）と Locust シナリオ（`locustfile.py`）を `tests/load/` に配置し、対象エンドポイントとテストデータを整備する
3. Azure Load Testing リソースへシナリオをアップロードし、負荷プロファイル（ランプアップ、継続時間、最大ユーザー数）を設定する
4. 試験を実行し、レスポンスタイム、スループット、エラー率、失敗トランザクションを確認する
5. Playwright の E2E テストを `tests/e2e/playwright.spec.ts` に実装し、主要ユーザーフロー（ログイン、作成、更新、削除など）を網羅する
6. `npx playwright test` を CI で実行し、失敗時にスクリーンショット・トレース・動画を収集して保存する
7. 負荷試験結果と E2E 結果を同一リリース単位で紐付け、リリース可否判定に利用する
8. 結果サマリと改善アクション（ボトルネック、リトライ方針、クエリ最適化候補）をテスト記録へ反映する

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

作業手順:

1. コンテナアプリ向けに Application Insights 接続設定を追加し、環境変数またはシークレット経由で注入する
2. OpenTelemetry または Application Insights SDK で `request`、`dependency`、`exception`、`trace` を送信する実装を有効化する
3. AKS/コンテナ実行環境からのテレメトリ送信を確認し、送信失敗時の再試行とバッファ設定を調整する
4. `Application Map` でサービス間依存関係を確認し、VM 側サービスとコンテナ側サービスの接続が可視化されることを確認する
5. `Requests`、`Dependencies`、`Failures` で主要メトリクスを比較し、VM/コンテナ間のレイテンシ差異とエラー傾向を分析する
6. Log Analytics で相関クエリを作成し、共通の `operation_Id` や `cloud_RoleName` で横断分析できるようにする
7. 重要アラート（エラー率上昇、依存先遅延、可用性低下）を設定し、通知先と運用手順を明確化する
8. 検証結果と比較観点を `note/container/observability.md` に記録し、VM 側の観測結果と並べて再確認できる状態にする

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

GitHub Actions で削除する場合（推奨）:

1. `Actions` から `VM Destroy (Resource Group)`（`.github/workflows/VM-destroy.yml`）を開く
2. `Run workflow` で `resource_group` に削除対象の RG 名を指定する
3. `confirm` に **`DELETE`** を入力する
4. 必要に応じて `wait_for_completion` を `true`/`false` で選択して実行する

ローカル CLI で削除する場合:

```powershell
# 例: Terraform 管理リソース削除
terraform destroy

# 例: RG 単位で削除（注意して実行）
az group delete --name <RESOURCE_GROUP> --yes --no-wait
```

コスト最適化のため、検証後は不要リソースを削除してください。
