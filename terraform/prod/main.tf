provider "google" {
  project = var.project_id
  region  = var.region

  # Keep the provider from adding its own label to the resources it creates.
  add_terraform_attribution_label = false
}

provider "kubernetes" {
  host                   = "https://${google_container_cluster.main.endpoint}"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(google_container_cluster.main.master_auth[0].cluster_ca_certificate)
}

data "google_client_config" "default" {}

data "google_project" "current" {
  project_id = var.project_id
}