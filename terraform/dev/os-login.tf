# Changing project metadata requires actAs on the service accounts the VMs run as.
resource "google_service_account_iam_member" "terraform_sa_node_sa_user" {
  service_account_id = google_service_account.kubernetes.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.terraform_sa.email}"
}

resource "google_compute_project_metadata_item" "enable_oslogin" {
  project = var.project_id
  key     = "enable-oslogin"
  value   = "TRUE"

  depends_on = [google_service_account_iam_member.terraform_sa_node_sa_user]
}
