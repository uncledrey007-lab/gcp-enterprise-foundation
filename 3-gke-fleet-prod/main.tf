variable "prod_folder_id" {
  type = string
}

variable "billing_account" {
  type = string
}

variable "host_project_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-north1"
}

resource "google_project" "gke_service_project_a" {
  name            = "prj-prod-gke-app-a"
  project_id      = "prj-prod-gke-app-a-01"
  folder_id       = var.prod_folder_id
  billing_account = var.billing_account
}

resource "google_compute_shared_vpc_service_project" "service_a" {
  host_project    = var.host_project_id
  service_project = google_project.gke_service_project_a.project_id
}

resource "google_container_cluster" "primary" {
  name     = "gke-prod-cluster-a"
  project  = google_project.gke_service_project_a.project_id
  location = var.region

  network    = "projects/${var.host_project_id}/global/networks/vpc-prod-shared"
  subnetwork = var.subnet_id

  remove_default_node_pool = true
  initial_node_count       = 1

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods-range"
    services_secondary_range_name = "services-range"
  }

  workload_identity_config {
    workload_pool = "${google_project.gke_service_project_a.project_id}.svc.id.goog"
  }

  depends_on = [google_compute_shared_vpc_service_project.service_a]
}

# Register GKE Cluster into the GKE Fleet
resource "google_gke_hub_membership" "fleet_membership_a" {
  membership_id = "gke-prod-cluster-a"
  project       = google_project.gke_service_project_a.project_id

  endpoint {
    gke_cluster {
      resource_link = "//://googleapis.com{google_container_cluster.primary.id}"
    }
  }
}
