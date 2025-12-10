# =============================================================================
# Load Balancer
# =============================================================================

# -----------------------------------------------------------------------------
# Load Balancer Resource
# -----------------------------------------------------------------------------

resource "hcloud_load_balancer" "k3s_cluster" {
  name               = local.lb_name
  load_balancer_type = var.lb_type
  location           = var.location

  labels = local.common_labels
}

# -----------------------------------------------------------------------------
# Network Attachment
# -----------------------------------------------------------------------------

resource "hcloud_load_balancer_network" "k3s_network" {
  load_balancer_id = hcloud_load_balancer.k3s_cluster.id
  network_id       = hcloud_network.k3s_network.id
  ip               = "10.0.0.254" # Load balancer private IP
}

# -----------------------------------------------------------------------------
# Load Balancer Targets
# -----------------------------------------------------------------------------

resource "hcloud_load_balancer_target" "k3s_nodes" {
  count            = var.node_count
  type             = "server"
  load_balancer_id = hcloud_load_balancer.k3s_cluster.id
  server_id        = hcloud_server.k3s_nodes[count.index].id
  use_private_ip   = true
  depends_on       = [hcloud_load_balancer_network.k3s_network]
}

# -----------------------------------------------------------------------------
# Load Balancer Services
# -----------------------------------------------------------------------------

resource "hcloud_load_balancer_service" "k3s_http" {
  load_balancer_id = hcloud_load_balancer.k3s_cluster.id
  protocol         = "http"
  listen_port      = 80
  destination_port = 80

  # Enable Proxy Protocol to preserve client IP
  proxyprotocol = true

  health_check {
    protocol = "http"
    port     = 80
    interval = 15
    timeout  = 10
    retries  = 3
    http {
      path         = "/"
      status_codes = ["200", "301", "404"]
    }
  }
}

resource "hcloud_load_balancer_service" "k3s_https" {
  load_balancer_id = hcloud_load_balancer.k3s_cluster.id
  protocol         = "tcp"
  listen_port      = 443
  destination_port = 443

  # Enable Proxy Protocol to preserve client IP
  proxyprotocol = true

  health_check {
    protocol = "tcp"
    port     = 443
    interval = 15
    timeout  = 10
    retries  = 3
  }
}

resource "hcloud_load_balancer_service" "k3s_api" {
  load_balancer_id = hcloud_load_balancer.k3s_cluster.id
  protocol         = "tcp"
  listen_port      = 6443
  destination_port = 6443

  health_check {
    protocol = "tcp"
    port     = 6443
    interval = 15
    timeout  = 10
    retries  = 3
  }
}
