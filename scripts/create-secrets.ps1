$ErrorActionPreference = "Stop"

function New-SecureSecret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()

    try {
        $rng.GetBytes($bytes)
        return [Convert]::ToBase64String($bytes)
    }
    finally {
        $rng.Dispose()
    }
}

$context = kubectl config current-context

if ($LASTEXITCODE -ne 0) {
    throw "Unable to determine Kubernetes context."
}

Write-Host "Current Kubernetes context: $context"

$expectedContext = Read-Host "Enter the expected Kubernetes context"

if ($context -ne $expectedContext) {
    throw "Kubernetes context mismatch."
}

kubectl get namespace easyshop --context $context

if ($LASTEXITCODE -ne 0) {
    kubectl create namespace easyshop --context $context

    if ($LASTEXITCODE -ne 0) {
        throw "Namespace creation failed."
    }
}

kubectl get secret easyshop-secrets `
    --namespace easyshop `
    --context $context `
    --ignore-not-found `
    -o name | ForEach-Object {
        if ($_) {
            throw "Secret already exists. Aborting to prevent accidental rotation."
        }
    }

if ($LASTEXITCODE -ne 0) {
    throw "Unable to check existing secrets."
}

$secret = @{
    apiVersion = "v1"
    kind = "Secret"
    metadata = @{
        name = "easyshop-secrets"
        namespace = "easyshop"
    }
    type = "Opaque"
    stringData = @{
        JWT_SECRET = (New-SecureSecret)
        NEXTAUTH_SECRET = (New-SecureSecret)
    }
}

try {
    $secret | ConvertTo-Json -Depth 5 -Compress |
        kubectl create -f - --context $context

    if ($LASTEXITCODE -ne 0) {
        throw "Secret creation failed."
    }

    Write-Host "EasyShop secrets created successfully."
}
finally {
    Remove-Variable secret -ErrorAction SilentlyContinue
}