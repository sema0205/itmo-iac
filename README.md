# Инфраструктура как код: мини-проект и лаба 1

Сажин Семён, M4105.

Kubernetes-кластер из двух ВМ в Yandex Cloud: ВМ поднимает Terraform, ноды настраивает Ansible (Docker как CRI через cri-dockerd, kubeadm, Flannel), в кластер выкатывается приложение на Go. Отдельно в каталоге `lab1/` лежит лабораторная 1.

| Версия | Тег | ВМ | Пользователи |
|---|---|---|---|
| v1 | `v1.0` | 2 ноды: 2 vCPU (50%), 4 ГБ RAM | developer, admin |
| v2 | `v2.0` | 2 ноды: 4 vCPU (50%), 8 ГБ RAM | developer, admin, tester (developer удалён) |

## Структура

```
terraform/   ВМ, подсеть, группа безопасности; генерирует ansible/inventory.ini
ansible/     site.yml: пакеты, Docker + cri-dockerd, пользователи, kubeadm, Flannel, приложение
app/         приложение на Go и Dockerfile
k8s/         Deployment и Service (NodePort 30080)
lab1/        лаба 1: backend (Go) + frontend (nginx) + Postgres, Compose, Ansible
docs/img/    скриншоты к отчёту
```

## Как поднять

```bash
cd terraform
export TF_CLI_CONFIG_FILE=$PWD/terraform.rc   # зеркало провайдеров, registry.terraform.io из РФ недоступен
cp terraform.tfvars.example terraform.tfvars  # folder_id и путь к ключу сервисного аккаунта
terraform init && terraform apply

cd ../ansible
ansible-playbook site.yml
```

Docker Hub из РФ тоже недоступен, поэтому Ansible прописывает в Docker зеркало `dockerhub.timeweb.cloud`.

## Отчёт по шагам

STEPS_PLACEHOLDER
