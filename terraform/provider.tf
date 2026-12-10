terraform {
  required_version = ">= 1.5"
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.170"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# Ключ сервисного аккаунта лежит вне репозитория
provider "yandex" {
  service_account_key_file = pathexpand(var.sa_key_file)
  folder_id                = var.folder_id
  zone                     = var.zone
}
