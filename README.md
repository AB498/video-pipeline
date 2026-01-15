# Parallel Video Pipeline - Argo Workflows on Kubernetes

A proof-of-concept orchestration system for processing video data with dynamic parallelization.

***Note:** Randomized simulation wait time per process.*

## Pipeline Visualization

```mermaid
graph LR
    subgraph Infrastructure[Kubernetes Cluster]
        GP[General Pool]
        CP[High-CPU Pool]
    end

    subgraph Pipeline[Video Processing Pipeline]
        P0[Phase 0: Init]
        
        subgraph FanOut[Dynamic Parallel Processing]
            direction TB
            subgraph Interval_1[Interval 0-100]
                P1_1[Phase 1: Process] --> P2_1[Phase 2: Analyze]
            end
            subgraph Interval_2[Interval 100-200]
                P1_2[Phase 1: Process] --> P2_2[Phase 2: Analyze]
            end
            subgraph Interval_3[Interval 200-300]
                P1_3[Phase 1: Process] --> P2_3[Phase 2: Analyze]
            end
        end

        P3[Phase 3: Aggregate]
    end

    P0 -- Trigger --> P1_1 & P1_2 & P1_3
    P2_1 & P2_2 & P2_3 -- Fan-In --> P3

    %% Scheduling mapping
    P0 & P2_1 & P2_2 & P2_3 & P3 -.-> GP
    P1_1 & P1_2 & P1_3 -.-> CP
```

| Execution Phase | Interface View |
| :--- | :--- |
| **Workflow Scheduling** | ![Schedule](./imgs/schedule.png) |
| **DAG Visualization** | ![Schedule Graph](./imgs/schedule-graph.png) |
| **Pipeline Completion** | ![Completion](./imgs/completion.png) |

## Task

### Core Requirements
- ✅ **Phase 0 (Init)**: Single initialization pod checks video data availability
- ✅ **Phase 1 (Fan-Out)**: 3 parallel intervals processed simultaneously on high-CPU nodes
- ✅ **Phase 2 (Dynamic)**: Each interval's Phase 2 starts immediately after its Phase 1 completes
- ✅ **Phase 3 (Fan-In)**: Aggregation waits for all Phase 2 tasks to finish
- ✅ **Pod-per-Task**: Every workflow step runs as a distinct Kubernetes pod
- ✅ **Resource Isolation**: Phase 1 uses `node-type=high-cpu` with taints; Phases 0,2,3 use `node-type=general`
- ✅ **Persistent Storage**: Shared PersistentVolume mounted at `/data` for artifact passing
- ✅ **Dockerization**: Single Dockerfile packages all phase scripts (Python 3.11)
- ✅ **Orchestration**: Argo Workflows DAG defines dependencies and parallelism
- ✅ **Configuration**: Kubernetes manifests in `k8s/` (namespace, RBAC, storage, workflow)
- ✅ **Setup Guide**: Complete instructions below

### Extras
- ✅ **Operational Controls**: Start/stop/retry/resume workflows
- ✅ **Infrastructure as Code**: Terraform provisions GKE cluster with node pools and IAM (see `terraform/`)
- ✅ **CI/CD**: GitHub Actions workflow with linting, building, and testing (see `.github/workflows/ci.yaml`)
- ✅ **Logging Strategy**: Production monitoring

## Quick Start

### Prerequisites (Tested On)
- Docker 20.10+
- Kind 0.20+
- kubectl 1.28+

### Setup (Windows)
```powershell
# Run automated setup
.\scripts\setup-cluster.ps1

# Submit workflow
kubectl create -f k8s/workflow.yaml

# Access Argo UI
kubectl -n argo port-forward svc/argo-server 2746:2746
# Open http://localhost:2746
```

### Setup (Linux/macOS)
```bash
chmod +x scripts/*.sh
./scripts/setup-cluster.sh
./scripts/deploy-workflow.sh
```

## Architecture

**Technology Stack:**
- Orchestrator: Argo Workflows v3.5.5
- Container Runtime: Docker + Kind (Kubernetes in Docker)
- Language: Python 3.11
- Storage: Kubernetes PersistentVolume (hostPath)

**Workflow:**
```
Phase 0 (Init) → Phase 1 (3 parallel) → Phase 2 (3 parallel) → Phase 3 (Aggregate)
```

## Operational Commands

```bash
# Submit workflow
kubectl create -f k8s/workflow.yaml

# Monitor status
kubectl get workflows -n video-pipeline
kubectl get pods -n video-pipeline

# View logs
kubectl logs -n video-pipeline -l phase=1

# Stop workflow
kubectl delete workflow <name> -n video-pipeline

# Cleanup
kind delete cluster --name video-pipeline-cluster
```

## Testing

**Test CI/CD locally with act:**
```bash
act -j lint-python
```

## Project Structure
```
.
├── k8s/                    # Kubernetes manifests
│   ├── workflow.yaml       # Argo workflow definition
│   ├── namespace.yaml      # Namespace
│   ├── storage.yaml        # PV and PVC
│   └── rbac.yaml           # Service accounts
├── terraform/              # GKE infrastructure
│   ├── main.tf             # Cluster configuration
│   └── iam.tf              # Service accounts and IAM
├── .github/workflows/      # CI/CD pipeline
├── scripts/                # Setup automation
├── phase0.py - phase3.py   # Pipeline scripts
├── Dockerfile              # Container image
└── kind-config.yaml        # Local cluster config
```

---