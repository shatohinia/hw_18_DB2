#!/bin/bash

# Настройки
BACKUP_DIR="/backup/postgresql"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/backup_${DATE}.sql"
REMOTE_BACKUP_SERVER="backup@192.168.127.130"
REMOTE_BACKUP_PATH="/backup/postgresql/"
RETENTION_DAYS=7

# Создаём локальную директорию
mkdir -p ${BACKUP_DIR}

# Логирование
exec 1> >(logger -s -t $(basename $0)) 2>&1
echo "Starting backup at $(date)"

# Создаём дамп всех баз данных
pg_dumpall -U postgres > ${BACKUP_FILE}

# Проверяем успешность
if [ $? -eq 0 ]; then
    echo "Backup created: ${BACKUP_FILE}"
    # Сжимаем
    gzip ${BACKUP_FILE}
    echo "Backup compressed: ${BACKUP_FILE}.gz"
    
    # Отправляем на удалённый сервер (если доступен)
    if ping -c 1 ${REMOTE_BACKUP_SERVER%%@*} > /dev/null 2>&1; then
        rsync -avz ${BACKUP_DIR}/ ${REMOTE_BACKUP_SERVER}:${REMOTE_BACKUP_PATH}
        echo "Backup synced to remote server"
    else
        echo "Remote server not available, backup stored locally"
    fi
    
    # Удаляем старые бэкапы (старше RETENTION_DAYS дней)
    find ${BACKUP_DIR} -name "backup_*.sql.gz" -mtime +${RETENTION_DAYS} -delete
    echo "Old backups deleted (older than ${RETENTION_DAYS} days)"
else
    echo "ERROR: Backup failed!"
    exit 1
fi

echo "Backup completed at $(date)"
