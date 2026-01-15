# Terraform Variables for GKE Video Pipeline Cluster

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region for the cluster"
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name of the GKE cluster"
  type        = string
  default     = "video-pipeline-cluster"
}

variable "environment" {
  description = "Environment name (dev, staging, production)"
  type        = string
  default     = "production"
}

variable "general_node_count_min" {
  description = "Minimum number of nodes in general pool"
  type        = number
  default     = 3
}

variable "general_node_count_max" {
  description = "Maximum number of nodes in general pool"
  type        = number
  default     = 10
}

variable "highcpu_node_count_min" {
  description = "Minimum number of nodes in high-CPU pool"
  type        = number
  default     = 2
}

variable "highcpu_node_count_max" {
  description = "Maximum number of nodes in high-CPU pool"
  type        = number
  default     = 20
}

variable "general_machine_type" {
  description = "Machine type for general node pool"
  type        = string
  default     = "n2-standard-4"
}

variable "highcpu_machine_type" {
  description = "Machine type for high-CPU node pool"
  type        = string
  default     = "c2-standard-8"
}

variable "network_name" {
  description = "Name of the VPC network"
  type        = string
  default     = "video-pipeline-network"
}

variable "subnet_name" {
  description = "Name of the subnet"
  type        = string
  default     = "video-pipeline-subnet"
}

variable "subnet_cidr" {
  description = "CIDR range for the subnet"
  type        = string
  default     = "10.0.0.0/20"
}

variable "pods_cidr" {
  description = "CIDR range for pods"
  type        = string
  default     = "10.4.0.0/14"
}

variable "services_cidr" {
  description = "CIDR range for services"
  type        = string
  default     = "10.8.0.0/20"
}

variable "master_ipv4_cidr_block" {
  description = "CIDR block for the GKE master"
  type        = string
  default     = "172.16.0.0/28"
}

variable "enable_private_nodes" {
  description = "Enable private IP addresses for nodes"
  type        = bool
  default     = true
}

variable "enable_private_endpoint" {
  description = "Enable private endpoint for the cluster master"
  type        = bool
  default     = false
}

variable "authorized_networks" {
  description = "List of authorized networks that can access the cluster master"
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "labels" {
  description = "Labels to apply to resources"
  type        = map(string)
  default = {
    project     = "video-pipeline"
    managed-by  = "terraform"
  }
}
