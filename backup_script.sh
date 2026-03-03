#!/bin/bash

BACKUP_SOURCE="/home/s758434/files"
BACKUP_DIR="/home/s758434/backups"
REMOTE_USER="s758434"
REMOTE_HOST="10.10.2.141"
REMOTE_DIR="/var/backup/yp_backups"
PASSWORD="1234"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_NAME="backup_$DATE.tar.gz"

archive_files() {
  echo "Архивирование папки $BACKUP_SOURCE..."
  if tar -czf $BACKUP_DIR/$BACKUP_NAME -C $(dirname $BACKUP_SOURCE) $(basename $BACKUP_SOURCE)
  then
    echo "Архив $BACKUP_DIR/$BACKUP_NAME успешно создан"
    return 0
  else
    echo "Ошибка при создании архива"
    return 1
  fi
}

copy_to_remote() {
  echo "Проверка доступности сервера $REMOTE_HOST..."
  if ping -c 1 -W 3 $REMOTE_HOST &> /dev/null
  then
    echo "Сервер $REMOTE_HOST доступен"
    echo "Копирование архива на удаленный сервер..."
    if sshpass -p $PASSWORD scp $BACKUP_DIR/$BACKUP_NAME $REMOTE_USER@$REMOTE_HOST:$REMOTE_DIR
    then
      echo "Архив $BACKUP_NAME скопирован на удаленный сервер $REMOTE_HOST"
      return 0
    else
      echo "Ошибка при копировании архива $BACKUP_NAME на удаленный сервер $REMOTE_HOST"
      return 1
    fi
  else
    echo "Сервер $REMOTE_HOST недоступен"
    return 1
  fi
}

main() {
  echo "=== Запуск резервного копирования ==="
  echo "Время: $(date)"

  mkdir -p $BACKUP_DIR

  if archive_files
  then
    if copy_to_remote
    then
      echo "Резервное копирование завершено успешно"
      echo "Удаление локальной копии архива..."
      rm -f $BACKUP_DIR/$BACKUP_NAME
    else
      echo "Резервное копирование не завершено - ошибка при копировании на удаленный сервер"
    fi
  else
    echo "Резервное копирование не завершено - ошибка при архивации"
  fi
  echo "=== Завершено ==="
}

main