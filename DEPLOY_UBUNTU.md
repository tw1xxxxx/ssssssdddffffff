# Инструкция по деплою на Ubuntu сервер

## Подготовка на локальной машине

### 1. Создайте production build

```powershell
# Очистка
.\clean-for-deploy.ps1

# Установка зависимостей и сборка
cd Backend\ClientApp
npm install
npm run build
cd ..\..

# Подготовка к деплою
.\prepare-deploy.ps1
```

После выполнения в папке `Backend\publish` будет готовый production build.

## Деплой на Ubuntu сервер

### Вариант 1: Через SCP (Secure Copy)

#### 1. Создайте архив на локальной машине

```powershell
# В папке проекта
cd Backend
Compress-Archive -Path publish\* -DestinationPath restaurant-deploy.zip -Force
```

#### 2. Скопируйте архив на сервер

```bash
# На Ubuntu сервере создайте папку для приложения
sudo mkdir -p /var/www/restaurant
sudo chown $USER:$USER /var/www/restaurant

# С локальной машины (Windows PowerShell или WSL)
scp Backend\restaurant-deploy.zip user@your-server-ip:/var/www/restaurant/
```

#### 3. На сервере распакуйте и настройте

```bash
# Подключитесь к серверу
ssh user@your-server-ip

# Перейдите в папку приложения
cd /var/www/restaurant

# Распакуйте архив
unzip restaurant-deploy.zip -d .

# Удалите архив
rm restaurant-deploy.zip

# Установите права доступа
sudo chown -R www-data:www-data /var/www/restaurant
sudo chmod -R 755 /var/www/restaurant

# Убедитесь, что приложение может писать в wwwroot
sudo chmod -R 775 /var/www/restaurant/wwwroot
```

### Вариант 2: Через Git (рекомендуется)

#### 1. На сервере клонируйте репозиторий

```bash
# Установите Git если еще не установлен
sudo apt update
sudo apt install git -y

# Создайте папку для приложения
sudo mkdir -p /var/www/restaurant
sudo chown $USER:$USER /var/www/restaurant

# Клонируйте репозиторий
cd /var/www/restaurant
git clone your-repository-url .

# Или если репозиторий уже существует, обновите его
git pull origin main
```

#### 2. Соберите проект на сервере

```bash
cd /var/www/restaurant/Backend

# Установите .NET 8.0 SDK (если еще не установлен)
wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 8.0

# Добавьте .NET в PATH (добавьте в ~/.bashrc)
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$HOME/.dotnet:$HOME/.dotnet/tools

# Установите Node.js и npm (если еще не установлены)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Установите зависимости и соберите React
cd ClientApp
npm install
npm run build
cd ..

# Создайте production build
dotnet publish -c Release -o ./publish --no-self-contained

# Скопируйте build в wwwroot
cp -r ClientApp/build/* publish/wwwroot/build/

# Установите права доступа
sudo chown -R www-data:www-data /var/www/restaurant
sudo chmod -R 755 /var/www/restaurant
sudo chmod -R 775 /var/www/restaurant/Backend/publish/wwwroot
```

## Настройка systemd service

### 1. Создайте service файл

```bash
sudo nano /etc/systemd/system/restaurant.service
```

### 2. Вставьте следующую конфигурацию

```ini
[Unit]
Description=Restaurant Website .NET Application
After=network.target

[Service]
Type=notify
WorkingDirectory=/var/www/restaurant/Backend/publish
ExecStart=/usr/bin/dotnet /var/www/restaurant/Backend/publish/Backend.dll
Restart=always
RestartSec=10
KillSignal=SIGINT
SyslogIdentifier=restaurant
User=www-data
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=DOTNET_PRINT_TELEMETRY_MESSAGE=false
Environment=ASPNETCORE_URLS=http://localhost:5000

[Install]
WantedBy=multi-user.target
```

### 3. Активируйте и запустите service

```bash
# Перезагрузите systemd
sudo systemctl daemon-reload

# Включите автозапуск
sudo systemctl enable restaurant.service

# Запустите service
sudo systemctl start restaurant.service

# Проверьте статус
sudo systemctl status restaurant.service
```

## Настройка Nginx

### 1. Установите Nginx (если еще не установлен)

```bash
sudo apt update
sudo apt install nginx -y
```

### 2. Создайте конфигурацию сайта

```bash
sudo nano /etc/nginx/sites-available/restaurant
```

### 3. Вставьте следующую конфигурацию

```nginx
server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com;

    # Логи
    access_log /var/log/nginx/restaurant-access.log;
    error_log /var/log/nginx/restaurant-error.log;

    # Максимальный размер загружаемых файлов (для больших изображений)
    client_max_body_size 50M;

    # Проксирование API запросов
    location /api {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Таймауты для больших запросов
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Проксирование всех остальных запросов к .NET приложению
    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 4. Активируйте сайт

```bash
# Создайте символическую ссылку
sudo ln -s /etc/nginx/sites-available/restaurant /etc/nginx/sites-enabled/

# Удалите дефолтную конфигурацию (опционально)
sudo rm /etc/nginx/sites-enabled/default

# Проверьте конфигурацию
sudo nginx -t

# Перезагрузите Nginx
sudo systemctl reload nginx
```

## Настройка SSL (HTTPS) с Let's Encrypt

### 1. Установите Certbot

```bash
sudo apt install certbot python3-certbot-nginx -y
```

### 2. Получите SSL сертификат

```bash
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com
```

Certbot автоматически обновит конфигурацию Nginx для использования HTTPS.

## Обновление приложения

### Быстрое обновление (если используете Git)

```bash
# Подключитесь к серверу
ssh user@your-server-ip

# Перейдите в папку приложения
cd /var/www/restaurant

# Обновите код
git pull origin main

# Пересоберите проект
cd Backend/ClientApp
npm install
npm run build
cd ..
dotnet publish -c Release -o ./publish --no-self-contained
cp -r ClientApp/build/* publish/wwwroot/build/

# Перезапустите service
sudo systemctl restart restaurant.service

# Проверьте статус
sudo systemctl status restaurant.service
```

### Обновление через архив

```bash
# На локальной машине создайте новый архив
cd Backend
Compress-Archive -Path publish\* -DestinationPath restaurant-deploy.zip -Force

# Скопируйте на сервер
scp restaurant-deploy.zip user@your-server-ip:/tmp/

# На сервере
ssh user@your-server-ip

# Остановите service
sudo systemctl stop restaurant.service

# Создайте бэкап текущей версии
sudo cp -r /var/www/restaurant/Backend/publish /var/www/restaurant/Backend/publish.backup.$(date +%Y%m%d_%H%M%S)

# Распакуйте новую версию
cd /var/www/restaurant/Backend
sudo rm -rf publish/*
sudo unzip /tmp/restaurant-deploy.zip -d publish/
sudo rm /tmp/restaurant-deploy.zip

# Установите права доступа
sudo chown -R www-data:www-data /var/www/restaurant
sudo chmod -R 755 /var/www/restaurant
sudo chmod -R 775 /var/www/restaurant/Backend/publish/wwwroot

# Запустите service
sudo systemctl start restaurant.service

# Проверьте статус
sudo systemctl status restaurant.service
```

## Полезные команды

### Просмотр логов

```bash
# Логи приложения
sudo journalctl -u restaurant.service -f

# Логи Nginx
sudo tail -f /var/log/nginx/restaurant-access.log
sudo tail -f /var/log/nginx/restaurant-error.log
```

### Управление service

```bash
# Запустить
sudo systemctl start restaurant.service

# Остановить
sudo systemctl stop restaurant.service

# Перезапустить
sudo systemctl restart restaurant.service

# Проверить статус
sudo systemctl status restaurant.service

# Просмотр логов
sudo journalctl -u restaurant.service -n 50
```

### Проверка портов

```bash
# Проверить, слушает ли приложение на порту 5000
sudo netstat -tlnp | grep 5000

# Или
sudo ss -tlnp | grep 5000
```

## Устранение проблем

### Приложение не запускается

1. Проверьте логи:
   ```bash
   sudo journalctl -u restaurant.service -n 100
   ```

2. Проверьте права доступа:
   ```bash
   sudo chown -R www-data:www-data /var/www/restaurant
   sudo chmod -R 755 /var/www/restaurant
   ```

3. Проверьте, что .NET установлен:
   ```bash
   dotnet --version
   ```

### Nginx возвращает 502 Bad Gateway

1. Проверьте, что приложение запущено:
   ```bash
   sudo systemctl status restaurant.service
   ```

2. Проверьте, что приложение слушает на порту 5000:
   ```bash
   sudo netstat -tlnp | grep 5000
   ```

3. Проверьте логи Nginx:
   ```bash
   sudo tail -f /var/log/nginx/restaurant-error.log
   ```

### Ошибки с правами доступа

```bash
# Установите правильные права
sudo chown -R www-data:www-data /var/www/restaurant
sudo chmod -R 755 /var/www/restaurant
sudo chmod -R 775 /var/www/restaurant/Backend/publish/wwwroot
```

## Бэкапы

### Создание бэкапа

```bash
# Создайте скрипт для бэкапа
sudo nano /usr/local/bin/backup-restaurant.sh
```

Вставьте:

```bash
#!/bin/bash
BACKUP_DIR="/var/backups/restaurant"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR

# Бэкап файлов приложения
tar -czf $BACKUP_DIR/restaurant_$DATE.tar.gz /var/www/restaurant/Backend/publish/wwwroot/*.json

# Удалите бэкапы старше 30 дней
find $BACKUP_DIR -name "restaurant_*.tar.gz" -mtime +30 -delete

echo "Backup created: restaurant_$DATE.tar.gz"
```

Сделайте исполняемым:

```bash
sudo chmod +x /usr/local/bin/backup-restaurant.sh
```

Добавьте в cron для автоматических бэкапов:

```bash
sudo crontab -e
```

Добавьте строку (бэкап каждый день в 2:00):

```
0 2 * * * /usr/local/bin/backup-restaurant.sh
```

