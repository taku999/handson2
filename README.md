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
handson/
  handsonManual.md                 # ハンズオン本体手順書
  templates/
    azure_boards_vm_import.csv     # Azure Boards 取り込みテンプレート
    github_issues_vm_tasks.csv     # GitHub Issues 取り込みテンプレート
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
