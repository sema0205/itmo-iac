data "vkcs_compute_flavor" "node" {
  name = var.flavor
}

data "vkcs_images_image" "ubuntu" {
  visibility  = "public"
  default     = true
  most_recent = true
  properties = {
    mcs_os_distro  = "ubuntu"
    mcs_os_version = "22.04"
  }
}

data "vkcs_networking_network" "public" {
  name = var.network_name
  sdn  = "sprut"
}

locals {
  nodes = merge(
    { "k8s-cp" = "control_plane" },
    { for i in range(var.workers) : "k8s-worker-${i + 1}" => "workers" }
  )
}

resource "vkcs_compute_instance" "node" {
  for_each = local.nodes

  name               = each.key
  flavor_id          = data.vkcs_compute_flavor.node.id
  key_pair           = vkcs_compute_keypair.iac.name
  security_group_ids = [vkcs_networking_secgroup.k8s.id]
  availability_zone  = "MS1"

  block_device {
    uuid                  = data.vkcs_images_image.ubuntu.id
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = var.disk_size
    boot_index            = 0
    delete_on_termination = true
  }

  network {
    uuid = data.vkcs_networking_network.public.id
  }
}

# Инвентарь для Ansible собирается из созданных ВМ
resource "local_file" "inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/inventory.tftpl", {
    nodes = { for name, vm in vkcs_compute_instance.node : name => { ip = vm.access_ip_v4, group = local.nodes[name] } }
    users = var.users
  })
}

output "nodes" {
  value = { for name, vm in vkcs_compute_instance.node : name => vm.access_ip_v4 }
}
