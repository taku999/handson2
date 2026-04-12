param(
    [Parameter(Mandatory = $true)]
    [string]$RepoOwner,

    [Parameter(Mandatory = $true)]
    [string]$RepoName,

    [Parameter(Mandatory = $true)]
    [string]$BranchName,

    [Parameter(Mandatory = $true)]
    [string]$ResourceGroup,

    [string]$AppName = 'gha-oidc-vm-deploy',

    [string]$FederatedCredentialName = 'github-main',

    [switch]$UseEnvironment,

    [string]$EnvironmentName,

    [switch]$RegisterGitHubSecrets,

    [string]$GitHubRepo,

    [string]$VmAdminPublicKeyPath = "$env:USERPROFILE\.ssh\azure-vm-runner.pub"
)

$ErrorActionPreference = 'Stop'

function Assert-CommandAvailable {
    param(
        [Parameter(Mandatory = $true)]
        [string]$CommandName
    )

    if (-not (Get-Command $CommandName -ErrorAction SilentlyContinue)) {
        throw "Required command '$CommandName' was not found in PATH."
    }
}

Assert-CommandAvailable -CommandName 'az'

if ($RegisterGitHubSecrets) {
    Assert-CommandAvailable -CommandName 'gh'
}

if ($UseEnvironment -and [string]::IsNullOrWhiteSpace($EnvironmentName)) {
    throw 'When -UseEnvironment is specified, -EnvironmentName is required.'
}

if ($RegisterGitHubSecrets -and [string]::IsNullOrWhiteSpace($GitHubRepo)) {
    throw 'When -RegisterGitHubSecrets is specified, -GitHubRepo must be provided in the form ORG/REPO.'
}

Write-Host 'Checking Azure context...'
$subscriptionId = az account show --query id -o tsv
$tenantId = az account show --query tenantId -o tsv

if (-not $subscriptionId) {
    throw 'Azure subscription is not selected. Run az login and az account set first.'
}

Write-Host "Checking resource group '$ResourceGroup'..."
$resourceGroupExists = az group exists --name $ResourceGroup
if ($resourceGroupExists -ne 'true') {
    throw "Resource group '$ResourceGroup' does not exist. Create it before running this script."
}

$resourceGroupScope = az group show --name $ResourceGroup --query id -o tsv

Write-Host "Creating Entra app registration '$AppName'..."
$appId = az ad app create --display-name $AppName --query appId -o tsv

Write-Host 'Creating service principal...'
az ad sp create --id $appId | Out-Null

$appObjectId = az ad app show --id $appId --query id -o tsv
$spObjectId = az ad sp show --id $appId --query id -o tsv

if ($UseEnvironment) {
    $subject = "repo:$RepoOwner/$RepoName:environment:$EnvironmentName"
}
else {
    $subject = "repo:$RepoOwner/$RepoName:ref:refs/heads/$BranchName"
}

$federatedCredential = @{
    name = $FederatedCredentialName
    issuer = 'https://token.actions.githubusercontent.com'
    subject = $subject
    audiences = @('api://AzureADTokenExchange')
} | ConvertTo-Json -Depth 5

$tempFile = Join-Path ([System.IO.Path]::GetTempPath()) "federated-credential-$($appId).json"
$federatedCredential | Set-Content -Path $tempFile -Encoding utf8

try {
    Write-Host 'Creating federated credential...'
    az ad app federated-credential create --id $appObjectId --parameters $tempFile | Out-Null
}
finally {
    if (Test-Path $tempFile) {
        Remove-Item $tempFile -Force
    }
}

Write-Host "Assigning Contributor on '$ResourceGroup'..."
az role assignment create `
    --assignee-object-id $spObjectId `
    --assignee-principal-type ServicePrincipal `
    --role Contributor `
    --scope $resourceGroupScope | Out-Null

Write-Host ''
Write-Host 'OIDC bootstrap completed.' -ForegroundColor Green
Write-Host ''
Write-Host 'Use these GitHub Actions secrets:' -ForegroundColor Cyan
Write-Host "AZURE_CLIENT_ID=$appId"
Write-Host "AZURE_TENANT_ID=$tenantId"
Write-Host "AZURE_SUBSCRIPTION_ID=$subscriptionId"
Write-Host ''
Write-Host 'Federated credential subject:' -ForegroundColor Cyan
Write-Host $subject
Write-Host ''

if ($RegisterGitHubSecrets) {
    if (-not (Test-Path $VmAdminPublicKeyPath)) {
        throw "VM admin public key file was not found: $VmAdminPublicKeyPath"
    }

    Write-Host "Registering GitHub Actions secrets in '$GitHubRepo'..."
    gh secret set AZURE_CLIENT_ID --body $appId --repo $GitHubRepo
    gh secret set AZURE_TENANT_ID --body $tenantId --repo $GitHubRepo
    gh secret set AZURE_SUBSCRIPTION_ID --body $subscriptionId --repo $GitHubRepo
    gh secret set VM_ADMIN_PUBLIC_KEY --body (Get-Content $VmAdminPublicKeyPath -Raw) --repo $GitHubRepo
    Write-Host 'GitHub Actions secrets were registered.' -ForegroundColor Green
    Write-Host ''
}

Write-Host 'Suggested verification commands:' -ForegroundColor Cyan
Write-Host "az ad app federated-credential list --id $appObjectId"
Write-Host "az role assignment list --assignee $appId --scope $resourceGroupScope -o table"

if ($RegisterGitHubSecrets) {
    Write-Host "gh secret list --repo $GitHubRepo"
}