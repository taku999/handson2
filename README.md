# handson2

Azure DevOps と GitHub を併用し、VM パターンとコンテナパターンの 2 通りで
ハンズオンを実施するためのリポジトリです。

このリポジトリでは、以下を一連で検証します。

- IaC
- サンプルアプリ実装
- テスト
- CI/CD
- パッケージ公開と再利用
- 可観測性（インストルメンテーション）

## 目的

- 技術マトリクスから抽出した対象項目を、手順に沿って漏れなく実践する
- VM パターンで作成した成果物を、コンテナパターンで再利用する
- 2 パターンを再実行可能な形でドキュメント化する

## リポジトリ構成

```text
.github/
  workflows/
    VM-deploy.yml                  # VM デプロイ（OIDC + Bicep）
    VM-destroy.yml                 # VM 用 RG 削除ワークフロー
az-cli/
  setup-oidc.ps1                  # OIDC 初期設定ブートストラップ
handson/
  handsonManual.md                 # ハンズオン本体手順書
  templates/
    azure_boards_vm_import.csv     # Azure Boards 取り込みテンプレート
    github_issues_vm_tasks.csv     # GitHub Issues 取り込みテンプレート
help/
  sshkey-gen.md                    # SSH 鍵生成手順
  howTOgit-filter-repo.nd          # filter-repo 実施メモ
infra/
  vm/
    main.bicep                     # VM デプロイテンプレート
    main.json                      # Bicep 生成 ARM テンプレート
note/
  extracted_tech_items.csv         # 技術項目抽出結果
  handson_execution_result.md      # 技術項目対応表と実行結果
  vm/
    boards-dashboard.md            # VM パターンの補助メモ
prompt/
  create_handson.md                # 手順書生成時の要件
schedule/
  azure_boards_schedule_import.csv
  github_issues_schedule_import.csv
scripts/
  vm-setup.sh                      # CSE で実行する VM 初期設定
```

## まず読むファイル

1. `handson/handsonManual.md`
2. `note/handson_execution_result.md`
3. `note/extracted_tech_items.csv`

## 実施順序

1. VM 構築パターンの準備（作業項目作成と取り込み）
2. VM 構築パターン（VM-01 から VM-07）
3. コンテナ利用パターンの準備（作業項目作成と取り込み）
4. コンテナ利用パターン（CT-01 から CT-06）

詳細は `handson/handsonManual.md` を参照してください。

## 前提ツール

- Python 3.13+
- uv
- Azure CLI
- Terraform
- kubectl
- Helm
- Docker
- Git

## 運用メモ

- 機密情報はリポジトリにコミットしないでください
- 実行後は不要な Azure リソースを削除してコストを抑制してください

## 本日の更新（2026-04-12）

- OIDC 初期設定を自動化するスクリプトを追加しました: [az-cli/setup-oidc.ps1](az-cli/setup-oidc.ps1)
- VM デプロイ用 GitHub Actions を追加・実用化しました: [.github/workflows/VM-deploy.yml](.github/workflows/VM-deploy.yml)
- VM 用リソース削除ワークフローを追加しました: [.github/workflows/VM-destroy.yml](.github/workflows/VM-destroy.yml)
- VM IaC テンプレートを追加・更新しました: [infra/vm/main.bicep](infra/vm/main.bicep), [infra/vm/main.json](infra/vm/main.json)
- CSE 用セットアップスクリプトを追加しました: [scripts/vm-setup.sh](scripts/vm-setup.sh)
- 手順書を OIDC スクリプト実行フローに合わせて更新しました: [handson/handsonManual.md](handson/handsonManual.md)
- セキュリティ向上のため、SSH 許可元の既定値を全開放から制限付き CIDR へ変更しました
- パラメータファイル誤コミット防止のため、bicepparam を ignore 対象に追加しました: [.gitignore](.gitignore)
