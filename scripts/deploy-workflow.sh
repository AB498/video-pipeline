#!/bin/bash

# Deploy workflow script
# This script submits a new workflow to the cluster

set -e

echo "=========================================="
echo "Deploying Video Pipeline Workflow"
echo "=========================================="
echo ""

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo "ERROR: Cluster is not running or kubectl is not configured"
    exit 1
fi

# Check if Argo is installed
if ! kubectl get namespace argo &> /dev/null; then
    echo "ERROR: Argo namespace not found. Run setup-cluster.sh first."
    exit 1
fi

# Check if video-pipeline namespace exists
if ! kubectl get namespace video-pipeline &> /dev/null; then
    echo "ERROR: video-pipeline namespace not found. Run setup-cluster.sh first."
    exit 1
fi

# Submit workflow
echo "Submitting workflow..."
kubectl create -f k8s/workflow.yaml

# Get the workflow name
WORKFLOW_NAME=$(kubectl get workflows -n video-pipeline --sort-by=.metadata.creationTimestamp -o jsonpath='{.items[-1].metadata.name}')

echo ""
echo "Workflow submitted: $WORKFLOW_NAME"
echo ""
echo "To watch workflow progress:"
echo "  kubectl get workflow $WORKFLOW_NAME -n video-pipeline --watch"
echo ""
echo "To view logs:"
echo "  kubectl logs -n video-pipeline -l workflows.argoproj.io/workflow=$WORKFLOW_NAME"
echo ""
echo "To check pods:"
echo "  kubectl get pods -n video-pipeline -l workflows.argoproj.io/workflow=$WORKFLOW_NAME"
echo ""
echo "Access Argo UI:"
echo "  kubectl -n argo port-forward svc/argo-server 2746:2746"
echo "  Then open: http://localhost:2746"
echo ""
