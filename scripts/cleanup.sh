#!/bin/bash

# Cleanup script to delete the cluster and resources

set -e

echo "=========================================="
echo "Video Pipeline - Cleanup"
echo "=========================================="
echo ""

# Confirm deletion
read -p "Are you sure you want to delete the cluster? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo "Deleting Kind cluster..."
kind delete cluster --name video-pipeline-cluster

echo ""
echo "Cleaning up local data directory..."
rm -rf /tmp/video-pipeline-data

echo ""
echo "Cleanup complete!"
