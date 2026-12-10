data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

locals {
  nodes = merge(
    { "iac-k8s-cp" = "control_plane" },
    { for i in range(var.workers) : "iac-k8s-worker-${i + 1}" => "workers" }
  )
}

resource "yandex_compute_instance" "node" {
  for_each = local.nodes

  name        = each.key
  hostname    = each.key
  platform_id = "standard-v3"

  resources {
    cores         = var.cores
    memory        = var.memory
    core_fraction = var.core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.disk_size
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.iac.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.k8s.id]
  }

  scheduling_policy {
    preemptible = false
  }

  # Смена ресурсов и scheduling_policy требует остановки ВМ
  allow_stopping_for_update = true

  metadata = {
    ssh-keys = "ubuntu:${file(pathexpand(var.ssh_public_key))}"
  }
}

# Инвентарь для Ansible собирается из созданных ВМ
resource "local_file" "inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/inventory.tftpl", {
    nodes = { for name, vm in yandex_compute_instance.node : name => {
      ip    = vm.network_interface[0].nat_ip_address
      group = local.nodes[name]
    } }
    users         = var.users
    removed_users = var.removed_users
  })
}

output "nodes" {
  value = { for name, vm in yandex_compute_instance.node : name => vm.network_interface[0].nat_ip_address }
}
