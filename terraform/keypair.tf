resource "vkcs_compute_keypair" "iac" {
  name       = "itmo-iac"
  public_key = file(pathexpand(var.ssh_public_key))
}
