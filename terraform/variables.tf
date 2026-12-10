variable "flavor" {
  description = "Шаблон ВМ (vCPU и RAM)"
  type        = string
  default     = "STD3-2-4"
}

variable "disk_size" {
  description = "Размер диска ВМ, ГБ"
  type        = number
  default     = 20
}

variable "workers" {
  description = "Количество worker-нод"
  type        = number
  default     = 1
}

variable "network_name" {
  description = "Сеть с публичными адресами"
  type        = string
  default     = "internet"
}

variable "ssh_public_key" {
  description = "Путь к публичному SSH-ключу"
  type        = string
  default     = "~/.ssh/itmo_iac.pub"
}

variable "users" {
  description = "Пользователи, которых Ansible создаёт на всех нодах"
  type        = list(string)
  default     = ["developer", "admin"]
}
