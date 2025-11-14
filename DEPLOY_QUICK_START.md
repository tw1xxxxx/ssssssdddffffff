# Быстрый старт: Деплой проекта на сервер

## Подготовка проекта (на локальной машине)

### Вариант 1: Автоматическая подготовка (рекомендуется)

Запустите один скрипт, который выполнит все шаги:

```powershell
.\deploy-prepare.ps1
```

Этот скрипт:
- ✅ Очистит старые build файлы
- ✅ Установит зависимости React (если нужно)
- ✅ Соберет React приложение
- ✅ Подготовит wwwroot
- ✅ Опубликует .NET приложение
- ✅ Создаст архив для деплоя

### Вариант 2: Пошаговая подготовка

```powershell
# 1. Очистка
.\clean-for-deploy.ps1

# 2. Установка зависимостей и сборка React
cd Backend\ClientApp
npm install
npm run build
cd ..\..

# 3. Подготовка к деплою
.\prepare-deploy.ps1
```

## Результат подготовки

После выполнения скриптов у вас будет:

- **Backend\publish** - готовая папка для загрузки на сервер
- **Backend\restaurant-deploy.zip** - архив для удобной передачи на сервер

## Деплой на Ubuntu сервер

### 1. Загрузка файлов на сервер

#### Вариант A: Через SCP (архив)

```powershell
# На локальной машине
scp Backend\restaurant-deploy.zip user@your-server-ip:/tmp/
```

```bash
# На сервере
sudo mkdir -p /var/www/restaurant/Backend
cd /var/www/restaurant/Backend
sudo unzip /tmp/restaurant-deploy.zip -d publish/
sudo rm /tmp/restaurant-deploy.zip
```

#### Вариант B: Через Git

```bash
# На сервере
sudo mkdir -p /var/www/restaurant
cd /var/www/restaurant
git clone your-repository-url .
cd Backend
# Соберите проект на сервере (см. DEPLOY_UBUNTU.md)
```

### 2. Установка .NET 8.0 Runtime на сервере

```bash
wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 8.0 --runtime aspnetcore

# Добавьте в ~/.bashrc
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$HOME/.dotnet:$HOME/.dotnet/tools
source ~/.bashrc
```

### 3. Настройка systemd service

```bash
# Скопируйте service файл
sudo cp /var/www/restaurant/Backend/restaurant.service /etc/systemd/system/

# Отредактируйте пути в файле (если нужно)
sudo nano /etc/systemd/system/restaurant.service

# Обновите пути:
# WorkingDirectory=/var/www/restaurant/Backend/publish
# ExecStart=/usr/bin/dotnet /var/www/restaurant/Backend/publish/Backend.dll

# Перезагрузите systemd и запустите сервис
sudo systemctl daemon-reload
sudo systemctl enable restaurant.service
sudo systemctl start restaurant.service
sudo systemctl status restaurant.service
```

### 4. Настройка Nginx

```bash
sudo nano /etc/nginx/sites-available/restaurant
```

```nginx
server {
    listen 80;
    server_name yourdomain.com;

    # Статические файлы React
    location / {
        root /var/www/restaurant/Backend/publish/wwwroot/build;
        try_files $uri $uri/ /index.html;
    }

    # API проксирование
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
    }
}
```

```bash
# Активируйте конфигурацию
sudo ln -s /etc/nginx/sites-available/restaurant /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 5. Установка прав доступа

```bash
sudo chown -R www-data:www-data /var/www/restaurant
sudo chmod -R 755 /var/www/restaurant
sudo chmod -R 775 /var/www/restaurant/Backend/publish/wwwroot
```

## Проверка работы

1. Проверьте статус сервиса:
   ```bash
   sudo systemctl status restaurant.service
   ```

2. Проверьте логи:
   ```bash
   sudo journalctl -u restaurant.service -f
   ```

3. Откройте в браузере: `http://your-server-ip`

## Обновление проекта

### На локальной машине:
```powershell
.\deploy-prepare.ps1
```

### На сервере:
```bash
# Если используете Git
cd /var/www/restaurant
git pull origin main
cd Backend
# Пересоберите проект

# Или загрузите новый архив
sudo systemctl stop restaurant.service
sudo rm -rf /var/www/restaurant/Backend/publish/*
sudo unzip /tmp/restaurant-deploy.zip -d /var/www/restaurant/Backend/publish/
sudo systemctl start restaurant.service
```

## Важные замечания

- ⚠️ Убедитесь, что `ASPNETCORE_ENVIRONMENT=Production` установлен в systemd service
- ⚠️ Проверьте, что порт 5000 не заблокирован файрволом
- ⚠️ Для production рекомендуется настроить HTTPS через Let's Encrypt
- ⚠️ Регулярно делайте бэкапы базы данных (если используется)

## Дополнительная документация

- Подробная инструкция: `DEPLOY_UBUNTU.md`
- Настройка Nginx: `NGINX_CONFIG_GUIDE.md`
- Настройка systemd: `Backend/SERVICE_SETUP.md`

