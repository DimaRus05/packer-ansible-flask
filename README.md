# Практическая работа №13. Packer и Ansible

Русанов Дмитрий Сергеевич, ПМИ4

Собирал образ Ubuntu 24.04 ARM64 в QEMU на Mac с Apple Silicon. Для запуска ВМ использовал Lima.

## Сборка

Использовал Packer 1.12.0. Команды запускал из корня проекта.

```bash
brew install qemu lima ansible
mkdir -p .local/bin
curl -fL -o .local/packer.zip https://hashicorp-releases.yandexcloud.net/packer/1.12.0/packer_1.12.0_darwin_arm64.zip
echo '448bebeb5741eebd5fdc92609e75213665366970cd607ec57e7a5516d7067b3d  .local/packer.zip' |
  shasum -a 256 -c - && unzip -jo .local/packer.zip packer -d .local/bin
export PATH="$PWD/.local/bin:$PATH"
test -f .local/build-key || ssh-keygen -q -t ed25519 -N '' -f .local/build-key

packer init .
packer validate .
packer build .
```

Packer запускает `image.yml` и сохраняет готовый образ в `output/pr13-flask.qcow2`.

## Запуск и проверка

```bash
ansible-playbook -i inventory.ini deploy.yml
curl -i http://127.0.0.1:18080/
```

`deploy.yml` берёт путь к образу из `vars.yml` и создаёт ВМ в Lima. Внутри ВМ Nginx слушает порт 80 и передаёт запросы Gunicorn на порт 8000.

После перезагрузки проверил, что страница открывается до повторного запуска Ansible.

```bash
limactl stop pr13-flask
limactl start pr13-flask
limactl shell --workdir=/ pr13-flask systemctl is-active pr13-flask nginx
limactl shell --workdir=/ pr13-flask curl -i http://127.0.0.1:80/
ansible-playbook -i inventory.ini deploy.yml
limactl list
```

После повторного запуска осталась одна ВМ. Ansible показал `changed=0`.

[Вывод команд](result.txt). При проверке порт 18080 на Mac был занят, поэтому для тестовой ВМ указал `-e host_port=28080`.
