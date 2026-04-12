# Azure VM 用 SSH 鍵の作成手順

## 1. 鍵ペアの生成

```powershell
ssh-keygen -t ed25519 -C "azure-vm-runner" -f "$env:USERPROFILE\.ssh\azure-vm-runner"
```

| オプション | 説明 |
|---|---|
| `-t ed25519` | 推奨アルゴリズム（RSA より短く安全） |
| `-C "azure-vm-runner"` | 鍵を識別するコメント（任意） |
| `-f` | 保存先ファイルパス |

実行後に生成されるファイル:

| ファイル | 用途 |
|---|---|
| `~\.ssh\azure-vm-runner` | **秘密鍵**（絶対に共有しない） |
| `~\.ssh\azure-vm-runner.pub` | **公開鍵**（VM / パラメータファイルに貼り付ける） |

## 2. 公開鍵の内容を確認する

```powershell
Get-Content "$env:USERPROFILE\.ssh\azure-vm-runner.pub"
```

出力例:

```
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... azure-vm-runner
```

この1行全体をコピーして `main.bicepparam` の `adminPublicKey` に貼り付けます。

## 3. パラメータファイルへの設定

`infra/vm/main.bicepparam` の該当行を以下のように書き換えます:

```bicep
param adminPublicKey = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... azure-vm-runner'
```

## 4. SSH でのログイン確認（デプロイ後）

```powershell
ssh -i "$env:USERPROFILE\.ssh\azure-vm-runner" azureuser@<VM_PUBLIC_IP>
```

> `adminSourcePrefix` を自拠点のグローバル IP に絞ると、NSG で不特定の送信元からの SSH を遮断できます。  
> グローバル IP の確認: `curl -s https://ifconfig.me`
