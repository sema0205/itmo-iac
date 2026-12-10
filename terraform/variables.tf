variable "sa_key_file" {
  description = "JSON-ключ сервисного аккаунта Yandex Cloud"
  type        = string
  default     = "~/.config/yandex-cloud/key.json"
}

variable "folder_id" {
  description = "Каталог Yandex Cloud"
  type        = string
}

variable "zone" {
  type    = string
  default = "ru-central1-d"
}

variable "cores" {
  description = "vCPU на ноду"
  type        = number
  default     = 2
}

variable "memory" {
  description = "RAM на ноду, ГБ"
  type        = number
  default     = 6
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU, %"
  type        = number
  default     = 100
}

variable "disk_size" {
  description = "Размер диска, ГБ"
  type        = number
  default     = 15
}

variable "workers" {
  description = "Количество worker-нод"
  type        = number
  default     = 1
}

variable "ssh_public_key" {
  description = "Путь к публичному SSH-ключу"
  type        = string
  default     = "~/.ssh/itmo_iac_rsa.pub"
}

variable "users" {
  description = "Пользователи, которых Ansible создаёт на всех нодах"
  type        = list(string)
  default     = ["admin", "tester"]
}

variable "removed_users" {
  description = "Пользователи, которых Ansible удаляет со всех нод"
  type        = list(string)
  default     = ["developer"]
}
