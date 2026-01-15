# Terraform Outputs

output "cluster_name" {
  description = "Name of the GKE cluster"
  value       = google_container_cluster.primary.name
}

output "cluster_endpoint" {
  description = "Endpoint for the GKE cluster"
  value       = google_container_cluster.primary.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "CA certificate for the GKE cluster"
  value       = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "cluster_location" {
  description = "Location of the GKE cluster"
  value       = google_container_cluster.primary.location
}

output "network_name" {
  description = "Name of the VPC network"
  value       = google_compute_network.vpc.name
}

output "subnet_name" {
  description = "Name of the subnet"
  value       = google_compute_subnetwork.subnet.name
}

output "general_node_pool_name" {
  description = "Name of the general node pool"
  value       = google_container_node_pool.general.name
}

output "highcpu_node_pool_name" {
  description = "Name of the high-CPU node pool"
  value       = google_container_node_pool.high_cpu.name
}

output "artifacts_bucket_name" {
  description = "Name of the GCS bucket for artifacts"
  value       = google_storage_bucket.artifacts.name
}

output "artifacts_bucket_url" {
  description = "URL of the GCS bucket for artifacts"
  value       = google_storage_bucket.artifacts.url
}

# Service Account Emails
output "argo_workflow_service_account" {
  description = "Email of the Argo Workflow service account"
  value       = google_service_account.argo_workflow.email
}

output "phase_0_service_account" {
  description = "Email of the Phase 0 service account"
  value       = google_service_account.phase_0.email
}

output "phase_1_service_account" {
  description = "Email of the Phase 1 service account"
  value       = google_service_account.phase_1.email
}

output "phase_2_service_account" {
  description = "Email of the Phase 2 service account"
  value       = google_service_account.phase_2.email
}

output "phase_3_service_account" {
  description = "Email of the Phase 3 service account"
  value       = google_service_account.phase_3.email
}

# Kubectl command
output "kubectl_config_command" {
  description = "Command to configure kubectl"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.primary.name} --region ${google_container_cluster.primary.location} --project ${var.project_id}"
}

# Workload Identity annotations
output "workload_identity_annotations" {
  description = "Annotations for Kubernetes ServiceAccounts to use Workload Identity"
  value = {
    argo-workflow = "iam.gke.io/gcp-service-account=${google_service_account.argo_workflow.email}"
    phase-0       = "iam.gke.io/gcp-service-account=${google_service_account.phase_0.email}"
    phase-1       = "iam.gke.io/gcp-service-account=${google_service_account.phase_1.email}"
    phase-2       = "iam.gke.io/gcp-service-account=${google_service_account.phase_2.email}"
    phase-3       = "iam.gke.io/gcp-service-account=${google_service_account.phase_3.email}"
  }
}
