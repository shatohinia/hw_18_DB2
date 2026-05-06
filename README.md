# Домашнее задание №18: Отказоустойчивый кластер PostgreSQL

**Выполнил:** Шатохин Игорь  
**Дата:** 06.05.2026  
**Версии ПО:** PostgreSQL 16, Patroni 3.3, etcd 3.5

---

## 📌 Цель работы

Научиться реализовывать отказоустойчивое решение для баз данных на примере PostgreSQL:
- Создать два сервера с PostgreSQL в одной сети
- Настроить репликацию между серверами
- Обеспечить автоматическое переключение при отказе мастера
- Проверить сохранность данных после отказа
- Настроить резервное копирование

---

## 🏗️ Архитектура решения

| Сервер | IP-адрес | Роль | Компоненты |
|--------|----------|------|------------|
| pg-master | 192.168.127.128 | Master (Leader) | PostgreSQL, Patroni, etcd |
| pg-standby | 192.168.127.129 | Standby (Replica) | PostgreSQL, Patroni |


---

## ⚙️ Установка и настройка

### 1 Подготовка и установка PostgreSQL(на обеих вертуалках)

 - sudo apt update
 - sudo apt install postgresql postgresql-contrib -y
 - sudo systemctl stop postgresql(останавливаем Postgres на Slave-сервере)

### 2. Установка etcd(master-slave)
 - sudo apt install -y etcd
#### 2.1 Конфигурация /etc/default/etcd(на slave меняем ip на .129)
- ETCD_NAME="etcd-master"
- ETCD_DATA_DIR="/var/lib/etcd"
- ETCD_LISTEN_CLIENT_URLS="http://0.0.0.0:2379"
- ETCD_ADVERTISE_CLIENT_URLS="http://192.168.127.128:2379"
- ETCD_ENABLE_V2="true"

#### 3. Установка Patroni (оба сервера)
 - sudo apt install patroni
#### 3.2 Конфигурация Patroni
 - /etc/patroni.yml(на slave меняем `name: pg-standby` `connect_address: 192.168.127.129:5432`)

### 4 Systemd unit для Patroni(оба сервера)
 - /etc/systemd/system/patroni.service

#### 5 Запуск кластера
 - sudo systemctl start etcd
 - sudo systemctl start patroni(оба сервера)
 - sudo patronictl -c /etc/patroni.yml list(проверка)
#### 5.1 Проверка репликации
# На мастере
 - sudo -u postgres psql -c "CREATE TABLE test(id int);"
 - sudo -u postgres psql -c "CREATE TABLE test(id int);"
# На реплике
-sudo -u postgres psql -c "SELECT * FROM test;"

#### 6 Тест отказоустойчивости
####  6.1 Имитация отказа slave
 - sudo systemctl stop patroni
 - sudo patronictl -c /etc/patroni.yml list(проверка на master)
 - sudo -u postgres psql -c "SELECT * FROM test;" (проверка сохранности данных)
 - sudo systemctl start patroni

#### 7 Резервное копирование(опционально)
 - sudo mkdir -p /var/backup/postgresql
 - sudo chown postgres:postgres /var/backup/postgresql
 - /opt/backup/pg_backup_local.sh(создаем скрипт бэкапа)
 - sudo chmod +x /opt/backup/pg_backup_local.sh
 - 0 2 * * * /opt/backup/pg_backup_local.sh (настройка cron)
 - sudo -u postgres /opt/backup/pg_backup_local.sh(тестируем)
 - ls -la /var/backup/postgresql/(проверка)
 



