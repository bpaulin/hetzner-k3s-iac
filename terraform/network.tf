# =============================================================================
# Network Resources
# =============================================================================

# -----------------------------------------------------------------------------
# Private Network
# -----------------------------------------------------------------------------

resource "hcloud_network" "k3s_network" {
  name     = local.network_name
  ip_range = "10.0.0.0/16"

  labels = local.common_labels
}

resource "hcloud_network_subnet" "k3s_subnet" {
  network_id   = hcloud_network.k3s_network.id
  type         = "cloud"
  network_zone = "eu-central" # Must match location (nbg1 is in eu-central)
  ip_range     = "10.0.0.0/24"
}

# -----------------------------------------------------------------------------
# NAT Routing via Bastion
# -----------------------------------------------------------------------------

resource "hcloud_network_route" "internet_via_bastion" {
  network_id  = hcloud_network.k3s_network.id
  destination = "0.0.0.0/0"
  gateway     = "10.0.0.2" # Bastion private IP
  depends_on  = [hcloud_server_network.bastion_network]
}
