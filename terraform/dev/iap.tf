# Who gets through IAP to the hosts behind it. IAP itself is switched on per
# Service in apps/dev/gateway-staging/policies-monitoring.yaml.
#
# Authoritative for the role in this project, so members granted by hand are
# removed on the next apply.
resource "google_project_iam_binding" "iap_accessors" {
  project = var.project_id
  role    = "roles/iap.httpsResourceAccessor"
  members = var.iap_accessors
}
