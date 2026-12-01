variable "org_id" {
  type        = string
  description = "GCP Organization ID"
}

resource "google_folder" "common_networking" {
  display_name = "Common-Networking"
  parent       = "organizations/${var.org_id}"
}

resource "google_folder" "production" {
  display_name = "Production"
  parent       = "organizations/${var.org_id}"
}

# Guardrail: Enforce Uniform Bucket-Level Access across the Organization
resource "google_org_policy_policy" "uniform_bucket_access" {
  name   = "organizations/${var.org_id}/policies/storage.uniformBucketLevelAccess"
  parent = "organizations/${var.org_id}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}
