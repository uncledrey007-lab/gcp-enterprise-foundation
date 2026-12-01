variable "network_folder_id" {
  type = string
}

variable "billing_account" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-north1"
}

resource "google_project" "shared_vpc_host" {
  name            = "prj-net-shared-vpc-host"
  project_id      = "prj-net-shared-vpc-host-01"
  folder_id       = var.network_folder_id
  billing_account = var.billing_account
}

resource "google_compute_shared_vpc_host_project" "host" {
  project = google_project.shared_vpc_host.project_id
}

resource "google_compute_network" "shared_vpc" {
  name                    = "vpc-prod-shared"
  project                 = google_project.shared_vpc_host.project_id
  auto_create_subnetworks = false
  depends_on              = [google_compute_shared_vpc_host_project.host]
}

resource "google_compute_subnetwork" "gke_subnet_a" {
  name                     = "snet-gke-prod-a"
  project                  = google_project.shared_vpc_host.project_id
  region                   = var.region
  network                  = google_compute_network.shared_vpc.id
  ip_cidr_range            = "10.10.0.0/22"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods-range"
    ip_cidr_range = "10.20.0.0/16"
  }

  secondary_ip_range {
    range_name    = "services-range"
    ip_cidr_range = "10.30.0.0/20"
  }
}
