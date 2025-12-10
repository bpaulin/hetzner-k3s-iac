# =============================================================================
# Variables - Hetzner K3s Cluster
# =============================================================================

# =============================================================================
# Common Variables
# =============================================================================

variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key file"
  type        = string
}

# -----------------------------------------------------------------------------
# Environment Configuration
# -----------------------------------------------------------------------------

variable "environment" {
  description = "Environment name (staging, production, etc.)"
  type        = string
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "admin_ip" {
  description = "Admin IP address for SSH and API access (CIDR notation)"
  type        = string
}

# -----------------------------------------------------------------------------
# Cluster Configuration
# -----------------------------------------------------------------------------

variable "node_count" {
  description = "Number of K3s nodes to create"
  type        = number
  default     = 3
}

variable "server_type" {
  description = "Hetzner server type for K3s nodes"
  type        = string
  default     = "cax21"
}

variable "bastion_server_type" {
  description = "Hetzner server type for bastion host"
  type        = string
  default     = "cax11"
}

variable "server_image" {
  description = "OS image for servers"
  type        = string
  default     = "debian-12"
}

variable "location" {
  description = "Hetzner location for resources"
  type        = string
  default     = "nbg1"
}

# -----------------------------------------------------------------------------
# Load Balancer Configuration
# -----------------------------------------------------------------------------

variable "lb_type" {
  description = "Load balancer type"
  type        = string
  default     = "lb11"
}

# -----------------------------------------------------------------------------
# DNS Configuration
# -----------------------------------------------------------------------------

variable "domains" {
  description = "List of domains to manage DNS records for"
  type        = list(string)
  default     = []
}
