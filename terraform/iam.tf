# IAM Service Accounts for Video Pipeline

# Service Account for General Node Pool
resource "google_service_account" "general_nodes" {
  account_id   = "${var.cluster_name}-general-sa"
  display_name = "Service Account for General Node Pool"
  project      = var.project_id
}

# Service Account for High-CPU Node Pool
resource "google_service_account" "highcpu_nodes" {
  account_id   = "${var.cluster_name}-highcpu-sa"
  display_name = "Service Account for High-CPU Node Pool"
  project      = var.project_id
}

# Service Account for Argo Workflow Controller
resource "google_service_account" "argo_workflow" {
  account_id   = "${var.cluster_name}-argo-sa"
  display_name = "Service Account for Argo Workflows"
  project      = var.project_id
}

# Service Account for Phase 0 (Initialization)
resource "google_service_account" "phase_0" {
  account_id   = "${var.cluster_name}-phase0-sa"
  display_name = "Service Account for Phase 0 (Init)"
  project      = var.project_id
}

# Service Account for Phase 1 (Processing)
resource "google_service_account" "phase_1" {
  account_id   = "${var.cluster_name}-phase1-sa"
  display_name = "Service Account for Phase 1 (Process)"
  project      = var.project_id
}

# Service Account for Phase 2 (Analysis)
resource "google_service_account" "phase_2" {
  account_id   = "${var.cluster_name}-phase2-sa"
  display_name = "Service Account for Phase 2 (Analyze)"
  project      = var.project_id
}

# Service Account for Phase 3 (Aggregation)
resource "google_service_account" "phase_3" {
  account_id   = "${var.cluster_name}-phase3-sa"
  display_name = "Service Account for Phase 3 (Aggregate)"
  project      = var.project_id
}

# IAM Roles for Node Service Accounts

# General nodes - basic permissions
resource "google_project_iam_member" "general_nodes_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.general_nodes.email}"
}

resource "google_project_iam_member" "general_nodes_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.general_nodes.email}"
}

resource "google_project_iam_member" "general_nodes_monitoring_viewer" {
  project = var.project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.general_nodes.email}"
}

# High-CPU nodes - same as general
resource "google_project_iam_member" "highcpu_nodes_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.highcpu_nodes.email}"
}

resource "google_project_iam_member" "highcpu_nodes_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.highcpu_nodes.email}"
}

resource "google_project_iam_member" "highcpu_nodes_monitoring_viewer" {
  project = var.project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.highcpu_nodes.email}"
}

# GCS Bucket for Artifacts
resource "google_storage_bucket" "artifacts" {
  name          = "${var.project_id}-video-pipeline-artifacts-${var.environment}"
  location      = var.region
  project       = var.project_id
  force_destroy = false
  
  uniform_bucket_level_access = true
  
  versioning {
    enabled = true
  }
  
  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type = "Delete"
    }
  }
  
  labels = var.labels
}

# IAM binding for Argo Workflows SA - GCS access
resource "google_storage_bucket_iam_member" "argo_workflow_gcs" {
  bucket = google_storage_bucket.artifacts.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.argo_workflow.email}"
}

# IAM binding for Phase 0 SA - GCS read
resource "google_storage_bucket_iam_member" "phase_0_gcs" {
  bucket = google_storage_bucket.artifacts.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.phase_0.email}"
}

# IAM binding for Phase 1 SA - GCS read/write
resource "google_storage_bucket_iam_member" "phase_1_gcs" {
  bucket = google_storage_bucket.artifacts.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.phase_1.email}"
}

# IAM binding for Phase 2 SA - GCS read/write
resource "google_storage_bucket_iam_member" "phase_2_gcs" {
  bucket = google_storage_bucket.artifacts.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.phase_2.email}"
}

# IAM binding for Phase 3 SA - GCS read/write
resource "google_storage_bucket_iam_member" "phase_3_gcs" {
  bucket = google_storage_bucket.artifacts.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.phase_3.email}"
}

# Workload Identity bindings
# Bind Kubernetes ServiceAccount to Google ServiceAccount

resource "google_service_account_iam_member" "argo_workload_identity" {
  service_account_id = google_service_account.argo_workflow.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[video-pipeline/argo-workflow]"
}

resource "google_service_account_iam_member" "phase_0_workload_identity" {
  service_account_id = google_service_account.phase_0.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[video-pipeline/phase-0-sa]"
}

resource "google_service_account_iam_member" "phase_1_workload_identity" {
  service_account_id = google_service_account.phase_1.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[video-pipeline/phase-1-sa]"
}

resource "google_service_account_iam_member" "phase_2_workload_identity" {
  service_account_id = google_service_account.phase_2.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[video-pipeline/phase-2-sa]"
}

resource "google_service_account_iam_member" "phase_3_workload_identity" {
  service_account_id = google_service_account.phase_3.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[video-pipeline/phase-3-sa]"
}

# Container Registry IAM - allow pulling images
resource "google_project_iam_member" "argo_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.argo_workflow.email}"
}

resource "google_project_iam_member" "phase_0_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.phase_0.email}"
}

resource "google_project_iam_member" "phase_1_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.phase_1.email}"
}

resource "google_project_iam_member" "phase_2_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.phase_2.email}"
}

resource "google_project_iam_member" "phase_3_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.phase_3.email}"
}
