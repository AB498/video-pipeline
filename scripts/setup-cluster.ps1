# Setup script for video pipeline cluster
$ErrorActionPreference = "Stop"

# Check prerequisites
if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Docker not found. Install with: choco install docker-desktop" -ForegroundColor Red
    exit 1
}
if (!(Get-Command kind -ErrorAction SilentlyContinue)) {
    Write-Host "Kind not found. Install with: choco install kind" -ForegroundColor Red
    exit 1
}
if (!(Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "kubectl not found. Install with: choco install kubernetes-cli" -ForegroundColor Red
    exit 1
}


# Create cluster
Write-Host "Setting up Kind cluster..." -ForegroundColor Yellow
$existingCluster = kind get clusters | Select-String "video-pipeline-cluster"
if ($existingCluster) { kind delete cluster --name video-pipeline-cluster }

kind create cluster --config kind-config.yaml --wait 5m
kubectl get nodes


# Install Argo
Write-Host "Installing Argo Workflows v3.5.5..." -ForegroundColor Yellow
kubectl create namespace argo 2>$null
kubectl apply -n argo -f "https://github.com/argoproj/argo-workflows/releases/download/v3.5.5/install.yaml"
kubectl wait --for=condition=Ready pods --all -n argo --timeout=5m

# Disable auth for local dev
$patchJson = '[{"op":"replace","path":"/spec/template/spec/containers/0/args","value":["server","--auth-mode=server","--secure=false"]}]'
kubectl patch deployment argo-server --namespace argo --type='json' -p $patchJson
kubectl wait --for=condition=Ready pods -l app=argo-server -n argo --timeout=5m


# Apply k8s manifests
Write-Host "Applying k8s manifests..." -ForegroundColor Yellow
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/storage.yaml
kubectl apply -f k8s/rbac.yaml
Start-Sleep -Seconds 3
kubectl get pv,pvc -n video-pipeline


# Build and load image
Write-Host "Building Docker image..." -ForegroundColor Yellow
docker build -t acme-video-pipeline:latest .
kind load docker-image acme-video-pipeline:latest --name video-pipeline-cluster

Write-Host ""
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host "Run: kubectl -n argo port-forward svc/argo-server 2746:2746"
Write-Host "Server: http://localhost:2746"
Write-Host "Submit workflow: kubectl create -f k8s/workflow.yaml"
