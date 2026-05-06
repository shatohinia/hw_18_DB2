#!/bin/bash
BACKUP_DIR="/var/backup/postgresql"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/backup_${DATE}.sql"

# Создаём директорию, если нет
mkdir -p ${BACKUP_DIR}

echo "$(date): Starting backup" >> ${BACKUP_DIR}/backup.log

# Создаём дамп
pg_dumpall -U postgres > ${BACKUP_FILE} 2>/dev/null

if [ $? -eq 0 ]; then
    gzip ${BACKUP_FILE}
    echo "$(date): Backup created: ${BACKUP_FILE}.gz" >> ${BACKUP_DIR}/backup.log
    # Удаляем бэкапы старше 7 дней (без смены рабочей директории)
    find ${BACKUP_DIR} -name "backup_*.sql.gz" -mtime +7 -delete 2>/dev/null
else
    echo "$(date): BACKUP FAILED!" >> ${BACKUP_DIR}/backup.log
fi
