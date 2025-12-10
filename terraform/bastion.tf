# =============================================================================
# Bastion Host - Jump Server with Public IP
# =============================================================================

# -----------------------------------------------------------------------------
# Bastion Server
# -----------------------------------------------------------------------------

resource "hcloud_server" "bastion" {
  name        = "${local.cluster_name}-bastion"
  image       = var.server_image
  server_type = var.bastion_server_type
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.main.id]

  public_net {
    ipv4_enabled = true
    ipv6_enabled = false
  }

  # Configure NAT functionality via cloud-init
  # Enables IP forwarding and masquerading to route traffic from private nodes to internet
  user_data = <<-EOF
    #cloud-config
    write_files:
      - path: /etc/network/interfaces
        content: |
          auto eth0
          iface eth0 inet dhcp
              post-up echo 1 > /proc/sys/net/ipv4/ip_forward
              post-up iptables -t nat -A POSTROUTING -s '10.0.0.0/16' -o eth0 -j MASQUERADE
        append: true

    runcmd:
      - reboot
  EOF

  labels = merge(local.common_labels, {
    role = "bastion"
  })

  lifecycle {
    ignore_changes = [
      ssh_keys,
      user_data,
      public_net
    ]
  }
}

# -----------------------------------------------------------------------------
# Network Attachment
# -----------------------------------------------------------------------------

resource "hcloud_server_network" "bastion_network" {
  server_id  = hcloud_server.bastion.id
  network_id = hcloud_network.k3s_network.id
  ip         = "10.0.0.2" # Bastion private IP
}
