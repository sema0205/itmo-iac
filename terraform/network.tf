# Квота на сети в каталоге выбрана, поэтому берём существующую сеть default
# и создаём в ней отдельную подсеть под учебный кластер
data "yandex_vpc_network" "default" {
  name = "default"
}

resource "yandex_vpc_subnet" "iac" {
  name           = "itmo-iac-subnet"
  network_id     = data.yandex_vpc_network.default.id
  zone           = var.zone
  v4_cidr_blocks = ["10.140.0.0/24"]
}
