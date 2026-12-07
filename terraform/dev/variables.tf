# All variables are stored in Secret Manager for security
# Values are provided via terraform.tfvars (fetched from Secret Manager in CI)

# Core Infrastructure Configuration
variable "project_id" {
  description = "Google Cloud project ID - kept in Secret Manager"
  type        = string
}

variable "region" {
  description = "Google Cloud region - kept in Secret Manager"
  type        = string
}

variable "zone" {
  description = "Google Cloud zone - kept in Secret Manager"
  type        = string
}

variable "github_repository" {
  description = "GitHub repository path (org/repo) for Workload Identity Federation - kept in Secret Manager"
  type        = string
}

variable "github_organization" {
  description = "GitHub organization name for Workload Identity Federation - kept in Secret Manager"
  type        = string
}

variable "github_organization_ids" {
  description = "Numeric IDs of the GitHub organizations allowed to use Workload Identity Federation. Unlike a name, an ID cannot be taken over if the organization is renamed or deleted"
  type        = list(string)
  default     = ["33871228", "61868437"]

  validation {
    condition     = length(var.github_organization_ids) > 0 && alltrue([for id in var.github_organization_ids : can(regex("^[0-9]+$", id))])
    error_message = "github_organization_ids must list at least one numeric organization ID."
  }
}

variable "k8s_deploy_allowed_repos" {
  description = "Repositories allowed to impersonate the k8s deploy and autodeploy service accounts - kept in Secret Manager"
  type        = list(string)
}

variable "disk_prefix" {
  description = "Prefix for disk names - kept in Secret Manager"
  type        = string
}

variable "shared_vpc_project" {
  description = "Shared VPC project ID - kept in Secret Manager"
  type        = string
}

variable "gke_security_group" {
  description = "GKE security group - kept in Secret Manager"
  type        = string
}

variable "global_ip_addresses" {
  description = "Global IP addresses for load balancers - kept in Secret Manager"
  type = object({
    demo_v4           = string
    demo_v6           = string
    staging_v4        = string
    staging_v6        = string
    staging_subnet_v4 = string
    staging_subnet_v6 = string
  })
}

# Cloud Armor Policy Names and Configurations
variable "cloud_armor_policies" {
  description = "Cloud Armor security policy names and configurations - kept in Secret Manager"
  type = map(object({
    name        = string
    preview     = optional(bool, false)
    enable_ddos = optional(bool, false)
  }))
}

# Sources exempt from the per-host request limits
variable "cloud_armor_trusted_ranges" {
  description = "Source ranges exempt from Cloud Armor throttling - kept in Secret Manager"
  sensitive   = true
  type        = list(string)

  # Cloud Armor takes at most 10 ranges per rule.
  validation {
    condition = (
      length(var.cloud_armor_trusted_ranges) >= 1 &&
      length(var.cloud_armor_trusted_ranges) <= 10 &&
      alltrue([for r in var.cloud_armor_trusted_ranges : can(cidrhost(r, 0)) && !can(regex("/0+$", r))])
    )
    error_message = "cloud_armor_trusted_ranges must hold 1-10 CIDR ranges, none of them /0."
  }
}

# PostgreSQL Database Configuration
variable "database_config" {
  description = "PostgreSQL database configuration - kept in Secret Manager"
  type = object({
    instance_name         = string
    database_version      = string
    tier                  = string
    edition               = optional(string, "ENTERPRISE")
    data_cache_enabled    = optional(bool, false)
    availability_type     = optional(string, "ZONAL")
    backup_start_time     = string
    backup_retention_days = number
    # Defaults to backup_retention_days when unset
    transaction_log_retention_days = optional(number)
    insights_enabled               = bool
    maintenance_window = object({
      day  = number
      hour = number
    })
    # Database flags for performance tuning (optional)
    database_flags = optional(map(string), {})
  })
}

# Service Account Configuration
variable "service_accounts" {
  description = "Service account names - kept in Secret Manager"
  type        = map(string)
}

# Storage Bucket Configuration
variable "storage_buckets" {
  description = "Storage bucket configuration - kept in Secret Manager"
  type = object({
    project_number            = string
    thanos_bucket_name        = string
    es_snapshot_bucket_name   = string
    postgres_dump_bucket_name = string
  })
}

# Network Configuration
variable "network_config" {
  description = "Network CIDR configuration - kept in Secret Manager"
  sensitive   = true
  type = object({
    master_ipv4_cidr_block = string
    pod_ipv4_cidr_block    = string
  })
}

# Snapshot Configuration
variable "snapshots" {
  description = "Snapshot names for disk restoration - kept in Secret Manager"
  type = object({
    staging_mongodb           = string
    demo_mongodb              = string
    staging_strapi            = string
    staging_community_service = string
  })
}

# reCAPTCHA Configuration
variable "recaptcha_site_key" {
  description = "reCAPTCHA site key for Cloud Armor redirect - kept in Secret Manager"
  type        = string
}

# Cloud Armor WAF Expressions
variable "cloud_armor_waf_expressions" {
  description = "Pre-built WAF expressions for Cloud Armor policies - kept in Secret Manager"
  sensitive   = true
  type        = map(string)
}

# Disk Configuration
variable "disk_labels" {
  description = "Common labels for all compute disks - kept in Secret Manager"
  type        = map(string)
}

# Snapshot Schedule Configuration
variable "snapshot_schedule_config" {
  description = "Snapshot schedule policy configuration - kept in Secret Manager"
  type = object({
    policy_name           = string
    max_retention_days    = number
    on_source_disk_delete = string
    days_in_cycle         = number
    start_time            = string
    storage_locations     = list(string) # e.g., ["eu"] for multi-region or ["europe-north1"] for regional
  })
}

# GKE Cluster Configuration
variable "gke_cluster_config" {
  description = "GKE cluster configuration - kept in Secret Manager"
  type = object({
    default_max_pods_per_node = number
    enable_shielded_nodes     = bool
    autoscaling_profile       = string
    release_channel           = string
    networking_mode           = string

    maintenance_policy = object({
      start_time = string
      end_time   = string
      recurrence = string
    })

    node_config = object({
      disk_size_gb    = number
      disk_type       = string
      image_type      = string
      machine_type    = string
      logging_variant = string
      labels          = map(string)
      oauth_scopes    = list(string)

      shielded_instance_config = object({
        enable_integrity_monitoring = bool
        enable_secure_boot          = bool
      })

      advanced_machine_features = object({
        threads_per_core = number
      })

      metadata        = map(string)
      resource_labels = map(string)
    })

    addons_config = object({
      gce_persistent_disk_csi_driver_enabled = bool
      horizontal_pod_autoscaling_disabled    = bool
      http_load_balancing_disabled           = bool
      network_policy_disabled                = bool
    })

    logging_config = object({
      enable_components = list(string)
    })

    monitoring_config = object({
      enable_components                       = list(string)
      advanced_datapath_observability_enabled = bool
    })

    network_policy = object({
      enabled  = bool
      provider = string
    })

    private_cluster_config = object({
      enable_private_nodes         = bool
      master_global_access_enabled = bool
    })

    service_external_ips_enabled = bool
    database_encryption_state    = string
    resource_labels              = map(string)
  })
}

# GKE Node Pool Configurations
variable "gke_node_pools" {
  description = "GKE node pool configurations - kept in Secret Manager"
  type = map(object({
    initial_node_count = number
    node_count         = optional(number)
    max_pods_per_node  = number

    autoscaling = optional(object({
      location_policy = string
      max_node_count  = number
    }))

    management = object({
      auto_repair  = bool
      auto_upgrade = bool
    })

    network_config = object({
      enable_private_nodes = bool
    })

    node_config = object({
      disk_size_gb    = number
      disk_type       = string
      image_type      = string
      machine_type    = string
      logging_variant = string
      labels          = optional(map(string), {})
      oauth_scopes    = list(string)

      shielded_instance_config = object({
        enable_integrity_monitoring = bool
        enable_secure_boot          = bool
      })

      advanced_machine_features = object({
        threads_per_core = number
      })

      metadata        = map(string)
      resource_labels = map(string)
    })

    queued_provisioning = object({
      enabled = bool
    })

    upgrade_settings = object({
      max_surge = number
      strategy  = string
    })
  }))
}

variable "k8s_namespaces" {
  description = "List of Kubernetes namespaces to create service accounts in - kept in Secret Manager"
  type        = list(string)
}

variable "k8s_service_accounts" {
  description = "List of Kubernetes service accounts to create for Workload Identity - kept in Secret Manager"
  type        = list(string)
}

variable "k8s_to_gcp_service_account_mapping" {
  description = "Mapping of Kubernetes service account names to GCP service account names - kept in Secret Manager"
  type        = map(string)
}

variable "monitoring_namespace" {
  description = "Monitoring namespace name - kept in Secret Manager"
  type        = string
}

variable "monitoring_cloud_sql_k8s_sa_name" {
  description = "Kubernetes service account name for monitoring cloud-sql-proxy - kept in Secret Manager"
  type        = string
}

variable "monitoring_cloud_sql_gcp_sa" {
  description = "GCP service account for monitoring cloud-sql-proxy - kept in Secret Manager"
  type        = string
}

variable "eso_namespace" {
  description = "External Secrets Operator namespace - kept in Secret Manager"
  type        = string
}

variable "eso_k8s_sa_name" {
  description = "Kubernetes service account name for External Secrets Operator - kept in Secret Manager"
  type        = string
}

variable "postgres_dump_namespace" {
  description = "Namespace running the pg_dump CronJobs - kept in Secret Manager"
  type        = string
}

variable "postgres_dump_k8s_sa_name" {
  description = "Kubernetes service account name for the pg_dump CronJobs - kept in Secret Manager"
  type        = string
}

variable "postgres_dump_gcp_sa" {
  description = "GCP service account for the pg_dump CronJobs - kept in Secret Manager"
  type        = string
}

variable "postgres_dump_db_user" {
  description = "PostgreSQL login used by the pg_dump CronJobs - kept in Secret Manager"
  type        = string
}

variable "postgres_dump_secret_id" {
  description = "Secret Manager secret id holding the pg_dump credentials - kept in Secret Manager"
  type        = string
}

variable "postgres_dump_retention_days" {
  description = "Days to keep pg_dump objects in the dump bucket before lifecycle deletion"
  type        = number
  default     = 30
}

variable "iap_accessors" {
  description = "Principals allowed through IAP, such as group:<address> - kept in Secret Manager"
  sensitive   = true
  type        = list(string)
  # With the default, nobody gets through IAP.
  default = []
}
