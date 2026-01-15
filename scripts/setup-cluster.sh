#!/bin/bash
set -e

# Check prerequisites
command -v docker >/dev/null 2>&1 || { echo "Docker not found. Please install it first."; exit 1; }
command -v kind >/dev/null 2>&1 || { echo "Kind not found. Install: curl -Lo ./kind https://kind.sigs.k8s.io/dl/latest/kind-linux-amd64 && chmod +x ./kind && sudo mv ./kind /usr/local/bin/"; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "kubectl not found. Please install it first."; exit 1; }


# Create cluster
echo "Setting up Kind cluster..."
kind get clusters | grep -q "video-pipeline-cluster" && kind delete cluster --name video-pipeline-cluster
kind create cluster --config kind-config.yaml --wait 5m
kubectl get nodes


# Install Argo
echo "Installing Argo Workflows v3.5.5..."
kubectl create namespace argo 2>/dev/null || true
kubectl apply -n argo -f https://github.com/argoproj/argo-workflows/releases/download/v3.5.5/install.yaml
kubectl wait --for=condition=Ready pods --all -n argo --timeout=5m

# Disable auth for local dev
kubectl patch deployment argo-server -n argo --type='json' -p='[{"op":"replace","path":"/spec/template/spec/containers/0/args","value":["server","--auth-mode=server","--secure=false"]}]'
kubectl wait --for=condition=Ready pods -l app=argo-server -n argo --timeout=5m


# Setup namespace and storage
echo "Applying k8s manifests..."
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/storage.yaml
kubectl apply -f k8s/rbac.yaml
sleep 3
kubectl get pv,pvc -n video-pipeline


# Build and load image
echo "Building Docker image..."
docker build -t acme-video-pipeline:latest .
kind load docker-image acme-video-pipeline:latest --name video-pipeline-cluster

echo ""
echo "Setup complete!"
echo "Run: kubectl -n argo port-forward svc/argo-server 2746:2746"
echo "Server: http://localhost:2746"
echo "Submit workflow: kubectl create -f k8s/workflow.yaml"
