# Инфраструктура как код: мини-проект и лаба 1

Сажин Семён, M4105.

Kubernetes-кластер из двух ВМ в Yandex Cloud. ВМ создаёт Terraform, ноды настраивает Ansible (Docker как CRI через cri-dockerd, kubeadm, Flannel), в кластер выкатывается приложение на Go. В каталоге `lab1/` лежит лабораторная 1.

| Версия | Тег | Ноды | Пользователи |
|---|---|---|---|
| v1 | `v1.0` | 2 ВМ: 2 vCPU (гарантия 50%), 4 ГБ RAM, 15 ГБ HDD | developer, admin |
| v2 | `v2.0` | 2 ВМ: 2 vCPU (гарантия 100%), 6 ГБ RAM, 15 ГБ HDD | admin, tester (developer удаляется) |

## Структура

```
terraform/   ВМ, подсеть, группа безопасности; генерирует ansible/inventory.ini
ansible/     site.yml: обновление пакетов, Docker + cri-dockerd, пользователи, kubeadm, Flannel, приложение
app/         приложение на Go и Dockerfile
k8s/         Deployment и Service (NodePort 30080)
lab1/        лаба 1: backend (Go) + frontend (nginx) + Postgres, Docker Compose, плейбук Ansible
docs/img/    скриншоты к отчёту
```

## Как поднять

```bash
cd terraform
export TF_CLI_CONFIG_FILE=$PWD/terraform.rc   # зеркало провайдеров Yandex
cp terraform.tfvars.example terraform.tfvars  # folder_id и путь к ключу сервисного аккаунта
terraform init && terraform apply

cd ../ansible
ansible-playbook site.yml
ansible-playbook ../lab1/playbook.yml -e lab1_repo=https://github.com/sema0205/itmo-iac.git
```

Docker Hub из РФ недоступен, поэтому Ansible прописывает в Docker зеркало `dockerhub.timeweb.cloud`.

## Отчёт по шагам

### 1. Облачная инфраструктура в Terraform

Провайдер `yandex-cloud/yandex`. Файлы: [provider.tf](terraform/provider.tf), [network.tf](terraform/network.tf), [secgroup.tf](terraform/secgroup.tf), [main.tf](terraform/main.tf), [variables.tf](terraform/variables.tf).
Создаются подсеть 10.140.0.0/24, группа безопасности (снаружи открыты 22, 6443, 8081, 30000–32767, между нодами весь трафик) и две ВМ Ubuntu 22.04 с публичными IP: `iac-k8s-cp` и `iac-k8s-worker-1`. ВМ прерываемые, так дешевле. Инвентарь для Ansible Terraform пишет сам по шаблону [inventory.tftpl](terraform/inventory.tftpl).

![terraform](docs/img/01_terraform_v1.png)

### 2. Ansible: Docker как CRI, обновления, пользователи

[ansible/site.yml](ansible/site.yml), первые две секции:
- `apt dist-upgrade`, установка `docker.io`, драйвер cgroup `systemd`;
- cri-dockerd 0.4.11, через него kubelet работает с Docker (`unix:///var/run/cri-dockerd.sock`);
- пользователи из `cluster_users` (в v1 это developer и admin) создаются на всех нодах и попадают в группу `docker`, им кладётся `~/.kube/config`. Docker и kubectl у них работают без sudo.

![users](docs/img/02_users_v1.png)

### 3. Кластер Kubernetes

kubeadm 1.31, сеть Flannel, 1 control plane и 1 worker. Worker присоединяется по команде, которую плейбук получает на control plane (`kubeadm token create --print-join-command`). В колонке CONTAINER-RUNTIME видно `docker://29.1.3`.

![cluster](docs/img/03_cluster_v1.png)

### 4. Приложение

[app/main.go](app/main.go): HTTP-сервис на Go. `/` отдаёт JSON с именем пода, версией и аптаймом, `/healthz` нужен для readiness-пробы.

### 5. Docker-образ

[app/Dockerfile](app/Dockerfile): многоэтапная сборка на `golang:1.22-alpine` и `alpine:3.20`, процесс запускается не от root. Реестра нет, поэтому Ansible собирает образ `iac-hello:<версия>` прямо на каждой ноде, а в Deployment стоит `imagePullPolicy: Never`.

![image](docs/img/05_image_v1.png)

### 6. Deployment

[k8s/deployment.yaml](k8s/deployment.yaml): 2 реплики, readiness-проба, лимиты ресурсов, Service типа NodePort на порту 30080. Приложение отвечает по публичным IP обеих нод.

![deploy](docs/img/06_deploy_v1.png)

### 7. Код в Git

Весь код лежит в этом репозитории, состояние v1 отмечено тегом `v1.0`. Ключи, `terraform.tfvars`, state и kubeconfig в git не попадают (см. [.gitignore](.gitignore)).

![git](docs/img/11_git.png)

### 8–9. Изменение инфраструктуры и код под неё

Что поменял в v2 (коммит с тегом `v2.0`):
- RAM нод 4 → 6 ГБ, гарантированная доля vCPU 50 → 100%;
- пользователи `developer, admin` → `admin, tester`, `developer` удаляется с нод через `removed_users`;
- версия приложения 1.0 → 2.0.

![plan v2](docs/img/10_plan_v2.png)

### 10. Новая инфраструктура с приложением

ВМ пересозданы с нуля (`terraform destroy` и `terraform apply`), потом заново прогнан `site.yml`. У нод 6 ГБ, пользователя developer больше нет, tester работает с Docker и kubectl без sudo, в кластере крутится приложение версии 2.0.

![terraform v2](docs/img/01_terraform_v2.png)
![users v2](docs/img/02_users_v2.png)
![cluster v2](docs/img/03_cluster_v2.png)
![deploy v2](docs/img/06_deploy_v2.png)

### 11. Версионирование

Обе версии лежат в репозитории под тегами `v1.0` и `v2.0`, разницу видно через `git diff v1.0 v2.0`.

## Лаба 1

Приложение из трёх компонентов: backend на Go ([lab1/backend](lab1/backend)), frontend на nginx ([lab1/frontend](lab1/frontend)), который проксирует `/api/` на backend, и Postgres. У каждого компонента свой Dockerfile, вместе их поднимает [docker-compose.yml](lab1/docker-compose.yml).

Плейбук [lab1/playbook.yml](lab1/playbook.yml) ставит на сервер Docker и Docker Compose, клонирует этот репозиторий из git и запускает `docker compose up -d --build`. Счётчик посещений хранится в Postgres.

![lab1 ansible](docs/img/07_lab1_ansible.png)
![lab1 compose](docs/img/08_lab1_compose.png)
![lab1 browser](docs/img/09_lab1_browser.png)
