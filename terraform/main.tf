# =============================================================================
# K3s Cluster Infrastructure on Hetzner Cloud
# =============================================================================

# -----------------------------------------------------------------------------
# Terraform Configuration
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.0"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

provider "hcloud" {
  # Uses HCLOUD_TOKEN environment variable
}

provider "cloudflare" {
  # Uses CLOUDFLARE_API_TOKEN environment variable
}

# -----------------------------------------------------------------------------
# Data Sources
# -----------------------------------------------------------------------------

# Cloudflare IP ranges for firewall rules
data "http" "cloudflare_ipv4" {
  url = "https://www.cloudflare.com/ips-v4"
}

data "http" "cloudflare_ipv6" {
  url = "https://www.cloudflare.com/ips-v6"
}

# -----------------------------------------------------------------------------
# Local Values
# -----------------------------------------------------------------------------

locals {
  # Cloudflare IP ranges
  cloudflare_ipv4    = split("\n", trimspace(data.http.cloudflare_ipv4.response_body))
  cloudflare_ipv6    = split("\n", trimspace(data.http.cloudflare_ipv6.response_body))
  all_cloudflare_ips = concat(local.cloudflare_ipv4, local.cloudflare_ipv6)

  # Naming - composed from project_name and environment
  cluster_name          = "${var.project_name}-${var.environment}"
  firewall_name         = "${local.cluster_name}-cluster-firewall"
  bastion_firewall_name = "${local.cluster_name}-bastion-firewall"
  lb_name               = "${local.cluster_name}-cluster-lb"
  network_name          = "${local.cluster_name}-private-network"

  # Common labels
  common_labels = {
    environment = var.environment
    cluster     = local.cluster_name
    managed_by  = "terraform"
  }
}
