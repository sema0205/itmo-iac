terraform {
  required_version = ">= 1.5"
  required_providers {
    vkcs = {
      source  = "vk-cs/vkcs"
      version = "~> 0.18"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# Логин, пароль и project_id сервисного аккаунта берутся из переменных окружения
# (VKCS_USERNAME, VKCS_PASSWORD, VKCS_PROJECT_ID), в репозиторий не попадают.
provider "vkcs" {
  user_domain_name = "service-users"
  region           = "RegionOne"
  auth_url         = "https://infra.mail.ru:35357/v3/"
}
