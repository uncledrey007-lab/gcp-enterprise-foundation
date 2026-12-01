terraform {
  required_version = ">= 1.6.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

variable "seed_project_id" {
  type        = string
  description = "Bootstrap seed project ID for Terraform state"
}

variable "region" {
  type    = string
  default = "europe-north1"
}

resource "google_storage_bucket" "tf_state" {
  name                        = "${var.seed_project_id}-tfstate"
  project                     = var.seed_project_id
  location                    = var.region
  force_destroy               = false
  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }
}
