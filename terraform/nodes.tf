# =============================================================================
# K3s Cluster Nodes - Private Servers without Public IP
# =============================================================================

# -----------------------------------------------------------------------------
# K3s Cluster Nodes
# -----------------------------------------------------------------------------

resource "hcloud_server" "k3s_nodes" {
  count       = var.node_count
  name        = "${local.cluster_name}-node-${count.index + 1}"
  image       = var.server_image
  server_type = var.server_type
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.main.id]

  public_net {
    ipv4_enabled = false
    ipv6_enabled = false
  }

  network {
    network_id = hcloud_network.k3s_network.id
    ip         = "10.0.0.${count.index + 11}" # Sequential IPs: 10.0.0.11, 10.0.0.12, 10.0.0.13, ...
  }

  # Configure networking to route internet traffic via bastion NAT gateway
  # Uses Hetzner network gateway (10.0.0.1) which routes to bastion via network_route
  user_data = <<-EOF
    #cloud-config
    write_files:
      - path: /etc/network/interfaces
        content: |
          auto enp7s0
          iface enp7s0 inet dhcp
              post-up echo "Waiting..."
              post-up ip route add default via 10.0.0.1
        append: true

      - path: /etc/resolvconf/resolv.conf.d/head
        content: |
          nameserver 185.12.64.2
          nameserver 185.12.64.1
        permissions: '0644'

    runcmd:
      - resolvconf -u
      - reboot
  EOF

  depends_on = [hcloud_network_subnet.k3s_subnet]

  labels = merge(local.common_labels, {
    role = "k3s-node"
  })

  lifecycle {
    ignore_changes = [
      ssh_keys,
      user_data,
      network,
      public_net
    ]
  }
}
