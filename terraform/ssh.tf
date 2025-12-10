# =============================================================================
# SSH Key Configuration
# =============================================================================

resource "hcloud_ssh_key" "main" {
  name       = "${var.project_name}-ssh-key"
  public_key = file(var.ssh_public_key_path)

  labels = {
    project    = var.project_name
    managed_by = "terraform"
  }
}
