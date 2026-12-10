resource "vkcs_networking_secgroup" "k8s" {
  name        = "k8s-nodes"
  description = "SSH, Kubernetes API, NodePort и трафик между нодами"
  sdn         = "sprut"
}

locals {
  tcp_ports = {
    ssh      = [22, 22]
    kube_api = [6443, 6443]
    nodeport = [30000, 32767]
  }
}

resource "vkcs_networking_secgroup_rule" "tcp" {
  for_each          = local.tcp_ports
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = each.value[0]
  port_range_max    = each.value[1]
  security_group_id = vkcs_networking_secgroup.k8s.id
}

# Ноды кластера видят друг друга по всем портам
resource "vkcs_networking_secgroup_rule" "internal" {
  direction         = "ingress"
  remote_group_id   = vkcs_networking_secgroup.k8s.id
  security_group_id = vkcs_networking_secgroup.k8s.id
}
