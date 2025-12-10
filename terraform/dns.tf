# =============================================================================
# DNS Records - Cloudflare
# =============================================================================

# -----------------------------------------------------------------------------
# Data Sources - Cloudflare Zones
# -----------------------------------------------------------------------------

# Lookup Cloudflare zone for each domain
data "cloudflare_zone" "domains" {
  for_each = toset(var.domains)
  name     = each.value
}

# -----------------------------------------------------------------------------
# DNS Records
# -----------------------------------------------------------------------------

# Create IPv4 A record for each domain pointing to Load Balancer
# Format: ipv4-{environment}.{domain} -> Load Balancer IPv4
# Example: ipv4-staging.example.com -> 1.2.3.4
resource "cloudflare_record" "ipv4" {
  for_each = toset(var.domains)

  zone_id = data.cloudflare_zone.domains[each.key].id
  name    = "ipv4-${var.environment}"
  content = hcloud_load_balancer.k3s_cluster.ipv4
  type    = "A"
  ttl     = 1 # Auto TTL
  proxied = false

  comment = "Managed by Terraform - Load Balancer IP for ${var.environment} environment"
}
