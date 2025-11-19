## Задание
Настроить регулярное резервное копирование:<br>
Создать папку, в которой пользователи хранят файлы и написать скрипт, который:
* Будет автоматически архивировать эти папки
* Регулярно копировать архив на другой сервер по протоколу SCP при помощи планировщика
## Задание №1. Настройка сервера, где будут храниться резервные копии
Настроим SSH-сервер для VM-01
```console
sudo apt update && sudo apt upgrade -y
sudo nano /etc/ssh/sshd_config
```
Port 22<br>
PermitRootLogin no<br>
PasswordAuthentication yes
```console
sudo systemctl restart sshd
mkdir -p /var/backup/yp_backups
sudo chown $USER:$USER /var/backup/yp_backups
chmod 750 /var/backup/yp_backups
sudo passwd s758434
```
## Задание №2. Настройте сервер, который будет принимать файлы
Установим пакет на VM-02 для аутентификации по паролю
```console
sudo apt update && sudo apt upgrade -y
sudo apt install sshpass
sudo passwd s758434
```
Проверим. Создадим тестовый файл и отправим его на VM-01
```console
touch test.txt
sshpass -p 1234 scp test.txt s758434@10.10.2.141:/var/backup/yp_backups
```
<img width="601" height="97" alt="image" src="https://github.com/user-attachments/assets/cc89026b-53e5-45f1-ba7e-98c24ebb5402" />

## Задание №3. Напишите скрипт
Создадим папку для бекапов и напишем скрипт
```console
mkdir files
mkdir backups
nano backup_script.sh
chmod +x backup_script.sh
```
Переменные

<img width="445" height="257" alt="image" src="https://github.com/user-attachments/assets/9d7be0ac-92c3-4af7-98b1-af7a4016e1da" />

Функция для архивирования

<img width="771" height="183" alt="image" src="https://github.com/user-attachments/assets/2b12e42f-d5d6-4380-8298-3348844fe38a" />

Функция для копирования на удаленный сервер

<img width="773" height="313" alt="image" src="https://github.com/user-attachments/assets/bba8ddf6-85ab-42ed-bdaa-f476984b6ba5" />

Главная функция

<img width="769" height="402" alt="image" src="https://github.com/user-attachments/assets/b2fb54b4-84de-4885-9fac-23c1c11c10b8" />

Проверим

<img width="775" height="242" alt="image" src="https://github.com/user-attachments/assets/82e59ba4-b652-4672-9de0-f13c4ea45dc5" />
<br>
<img width="606" height="73" alt="image" src="https://github.com/user-attachments/assets/aa8fc605-e96a-47df-952c-2232e53ce0db" />

## Задание №4. Создайте расписание для запуска при помощи systemd
Создадим юнит файл сервиса
```console
sudo nano /etc/systemd/system/backup.service
```
<img width="507" height="335" alt="image" src="https://github.com/user-attachments/assets/22dfd774-7593-4f14-8f22-a4913e843f6d" />

И таймер на каждые 10 минут

<img width="486" height="268" alt="image" src="https://github.com/user-attachments/assets/778736a4-20c8-4136-acad-9db0f71ace41" />

Добавим в автозагрузку сервис и таймер
```console
sudo systemctl enable backup.service
sudo systemctl enable backup.timer
```

Перезагрузим службу systemd
```console
sudo systemctl daemon-reload
```

И запустим сервис и таймер
```console
sudo systemctl start backup.service
sudo systemctl start backup.timer
```

Можно проверить их статусы

<img width="773" height="207" alt="image" src="https://github.com/user-attachments/assets/7e7ba5f9-c34a-45e5-9864-28d11f30ab4e" />

<img width="773" height="136" alt="image" src="https://github.com/user-attachments/assets/a966b524-30d3-4913-bb97-1ae10225a933" />

## Задание №5. Проверьте, что всё работает
Директория для архивации

<img width="451" height="128" alt="image" src="https://github.com/user-attachments/assets/f67093f4-80e5-4edd-8b89-08ab1a6e70dc" />

Заархивированная директория до удаления

<img width="426" height="101" alt="image" src="https://github.com/user-attachments/assets/472c44a7-8db0-4f14-8adf-3113f0852053" />

Этот же архив на другой ВМ

<img width="777" height="180" alt="image" src="https://github.com/user-attachments/assets/66d928bd-2433-42a0-946f-4fdf2c33b41f" />
