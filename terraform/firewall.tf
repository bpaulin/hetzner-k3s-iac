# =============================================================================
# Security Firewall Rules
# =============================================================================

# -----------------------------------------------------------------------------
# Bastion Firewall (separate, minimal rules)
# -----------------------------------------------------------------------------

resource "hcloud_firewall" "bastion_firewall" {
  name = local.bastion_firewall_name

  # SSH access from admin IP only
  rule {
    description     = "SSH access from admin IP"
    destination_ips = []
    direction       = "in"
    port            = "22"
    protocol        = "tcp"
    source_ips      = [var.admin_ip]
  }

  # Allow all outbound traffic (for accessing K3s nodes)
  rule {
    description     = "Allow all outbound traffic"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "1-65535"
    protocol        = "tcp"
    source_ips      = []
  }

  rule {
    description     = "Allow all outbound UDP traffic"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "1-65535"
    protocol        = "udp"
    source_ips      = []
  }
}

# Attach firewall to bastion only
resource "hcloud_firewall_attachment" "bastion_firewall_attachment" {
  firewall_id = hcloud_firewall.bastion_firewall.id
  server_ids  = [hcloud_server.bastion.id]
}

# -----------------------------------------------------------------------------
# K3s Cluster Firewall (nodes only)
# -----------------------------------------------------------------------------

resource "hcloud_firewall" "k3s_firewall" {
  name = local.firewall_name

  # -----------------------------------------------------------------------------
  # SSH Access Rules (bastion to nodes only)
  # -----------------------------------------------------------------------------

  # SSH access - bastion to nodes (private network)
  rule {
    description     = "SSH from bastion to cluster nodes (private network)"
    destination_ips = []
    direction       = "in"
    port            = "22"
    protocol        = "tcp"
    source_ips      = ["10.0.0.2/32"]
  }

  # -----------------------------------------------------------------------------
  # Kubernetes API Access
  # -----------------------------------------------------------------------------

  # Kubernetes API - admin + inter-node + Load Balancer
  rule {
    description     = "Kubernetes API access from admin, cluster nodes and Load Balancer"
    destination_ips = []
    direction       = "in"
    port            = "6443"
    protocol        = "tcp"
    source_ips      = concat([var.admin_ip], ["10.0.0.0/24"], [hcloud_load_balancer.k3s_cluster.ipv4])
  }

  # -----------------------------------------------------------------------------
  # HTTP/HTTPS Traffic (Cloudflare + Load Balancer)
  # -----------------------------------------------------------------------------

  # HTTPS - Cloudflare + Load Balancer
  rule {
    description     = "HTTPS from Cloudflare proxy and Load Balancer"
    destination_ips = []
    direction       = "in"
    port            = "443"
    protocol        = "tcp"
    source_ips      = concat(local.all_cloudflare_ips, [hcloud_load_balancer.k3s_cluster.ipv4])
  }

  # HTTP - Cloudflare + Load Balancer (for redirects)
  rule {
    description     = "HTTP from Cloudflare proxy and Load Balancer (redirects)"
    destination_ips = []
    direction       = "in"
    port            = "80"
    protocol        = "tcp"
    source_ips      = concat(local.all_cloudflare_ips, [hcloud_load_balancer.k3s_cluster.ipv4])
  }

  # -----------------------------------------------------------------------------
  # K3s Internal Communication (Private Network Only)
  # -----------------------------------------------------------------------------

  # K3s etcd communication
  rule {
    description     = "K3s etcd communication (private network)"
    destination_ips = []
    direction       = "in"
    port            = "2379-2380"
    protocol        = "tcp"
    source_ips      = ["10.0.0.0/24"]
  }

  # K3s kubelet API
  rule {
    description     = "K3s kubelet API (private network)"
    destination_ips = []
    direction       = "in"
    port            = "10250"
    protocol        = "tcp"
    source_ips      = ["10.0.0.0/24"]
  }

  # K3s flannel VXLAN
  rule {
    description     = "K3s flannel VXLAN (private network)"
    destination_ips = []
    direction       = "in"
    port            = "8472"
    protocol        = "udp"
    source_ips      = ["10.0.0.0/24"]
  }

  # -----------------------------------------------------------------------------
  # Outbound Rules (Allow nodes to access internet)
  # -----------------------------------------------------------------------------

  # Allow all outbound HTTP traffic
  rule {
    description     = "Allow all outbound HTTP traffic"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "80"
    protocol        = "tcp"
    source_ips      = []
  }

  # Allow all outbound HTTPS traffic
  rule {
    description     = "Allow all outbound HTTPS traffic"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "443"
    protocol        = "tcp"
    source_ips      = []
  }

  # Allow DNS queries
  rule {
    description     = "Allow DNS queries"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "53"
    protocol        = "udp"
    source_ips      = []
  }

  rule {
    description     = "Allow DNS queries over TCP"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "53"
    protocol        = "tcp"
    source_ips      = []
  }

  # Allow NTP (time synchronization)
  rule {
    description     = "Allow NTP traffic"
    destination_ips = ["0.0.0.0/0"]
    direction       = "out"
    port            = "123"
    protocol        = "udp"
    source_ips      = []
  }
}

# -----------------------------------------------------------------------------
# Firewall Attachments for K3s Nodes
# -----------------------------------------------------------------------------

# Note: K3s nodes are private-only servers without public IPs.
# Hetzner Cloud firewalls can only be attached to servers with public network interfaces.
# Therefore, the k3s_firewall defined above CANNOT be attached to the K3s nodes.
#
# Security for private-only K3s nodes is provided by:
# 1. Network isolation - nodes only accessible via private network (10.0.0.0/24)
# 2. Bastion host - sole entry point for SSH access
# 3. Load balancer - controls all external HTTP/HTTPS traffic
# 4. No public IPs - nodes cannot be directly accessed from internet
#
# If public IPs are added to nodes in the future, use hcloud_firewall_attachment
# to attach k3s_firewall to these servers.
