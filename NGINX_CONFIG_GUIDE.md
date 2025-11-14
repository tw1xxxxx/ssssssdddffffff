# Руководство по изменению конфигурации Nginx

## Основные команды

### 1. Открыть конфигурацию для редактирования

```bash
# Редактировать конфигурацию сайта
sudo nano /etc/nginx/sites-available/restaurant

# Или использовать другой редактор
sudo vi /etc/nginx/sites-available/restaurant
sudo gedit /etc/nginx/sites-available/restaurant
```

### 2. Проверить конфигурацию перед применением

```bash
# Проверить синтаксис конфигурации
sudo nginx -t

# Или более подробная проверка
sudo nginx -T
```

### 3. Применить изменения

```bash
# Перезагрузить конфигурацию (без простоя)
sudo systemctl reload nginx

# Или полный перезапуск (если reload не работает)
sudo systemctl restart nginx
```

## Полный процесс изменения конфигурации

### Шаг 1: Открыть файл конфигурации

```bash
sudo nano /etc/nginx/sites-available/restaurant
```

### Шаг 2: Внести изменения

Отредактируйте нужные параметры в файле.

### Шаг 3: Проверить конфигурацию

```bash
sudo nginx -t
```

Если видите `syntax is ok` и `test is successful` - можно применять.

### Шаг 4: Применить изменения

```bash
sudo systemctl reload nginx
```

### Шаг 5: Проверить что работает

```bash
# Проверить статус
sudo systemctl status nginx

# Проверить логи
sudo tail -f /var/log/nginx/error.log
```

## Типичные изменения конфигурации

### Изменить домен

```nginx
server {
    listen 80;
    server_name новый-домен.com www.новый-домен.com;  # Изменить здесь
    # ...
}
```

### Изменить порт приложения

```nginx
location /api {
    proxy_pass http://localhost:5000;  # Изменить порт здесь
    # ...
}

location / {
    proxy_pass http://localhost:5000;  # И здесь
    # ...
}
```

### Изменить максимальный размер загружаемых файлов

```nginx
server {
    # ...
    client_max_body_size 50M;  # Изменить размер здесь
    # ...
}
```

### Добавить новый location

```nginx
server {
    # ...
    
    location /новый-путь {
        proxy_pass http://localhost:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    # ...
}
```

## Пример полной конфигурации для ресторана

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

## Полезные команды

### Просмотр текущей конфигурации

```bash
# Показать активную конфигурацию
sudo nginx -T

# Показать только конфигурацию сайта
cat /etc/nginx/sites-available/restaurant

# Показать все активные сайты
ls -la /etc/nginx/sites-enabled/
```

### Работа с сайтами

```bash
# Активировать сайт (создать симлинк)
sudo ln -s /etc/nginx/sites-available/restaurant /etc/nginx/sites-enabled/

# Деактивировать сайт (удалить симлинк)
sudo rm /etc/nginx/sites-enabled/restaurant

# Проверить какие сайты активны
ls -la /etc/nginx/sites-enabled/
```

### Просмотр логов

```bash
# Логи ошибок в реальном времени
sudo tail -f /var/log/nginx/error.log

# Логи доступа
sudo tail -f /var/log/nginx/access.log

# Логи конкретного сайта
sudo tail -f /var/log/nginx/restaurant-error.log
sudo tail -f /var/log/nginx/restaurant-access.log
```

## Устранение проблем

### Ошибка "syntax error"

```bash
# Nginx покажет где ошибка
sudo nginx -t

# Пример вывода:
# nginx: [emerg] unexpected "}" in /etc/nginx/sites-available/restaurant:15
# nginx: configuration file /etc/nginx/nginx.conf test failed
```

Исправьте ошибку в указанной строке и проверьте снова.

### Nginx не перезагружается

```bash
# Проверить что процесс запущен
sudo systemctl status nginx

# Посмотреть детальные логи
sudo journalctl -u nginx -n 50

# Попробовать полный перезапуск
sudo systemctl restart nginx
```

### Проверить что порт не занят

```bash
# Проверить порт 80
sudo netstat -tlnp | grep :80

# Или
sudo ss -tlnp | grep :80
```

## Безопасное редактирование (с бэкапом)

```bash
# 1. Создать бэкап текущей конфигурации
sudo cp /etc/nginx/sites-available/restaurant /etc/nginx/sites-available/restaurant.backup.$(date +%Y%m%d_%H%M%S)

# 2. Отредактировать конфигурацию
sudo nano /etc/nginx/sites-available/restaurant

# 3. Проверить
sudo nginx -t

# 4. Если проверка прошла, применить
sudo systemctl reload nginx

# 5. Если что-то пошло не так, восстановить бэкап
sudo cp /etc/nginx/sites-available/restaurant.backup.* /etc/nginx/sites-available/restaurant
sudo systemctl reload nginx
```

## Быстрая команда для проверки и применения

```bash
# Проверить → Применить (если проверка успешна)
sudo nginx -t && sudo systemctl reload nginx && echo "✅ Конфигурация применена"
```

## Типичные изменения

### Изменить домен:
```bash
sudo nano /etc/nginx/sites-available/restaurant
# Изменить строку: server_name ...
sudo nginx -t && sudo systemctl reload nginx
```

### Изменить порт приложения:
```bash
sudo nano /etc/nginx/sites-available/restaurant
# Изменить: proxy_pass http://localhost:НОВЫЙ_ПОРТ
sudo nginx -t && sudo systemctl reload nginx
```

### Увеличить лимит загрузки файлов:
```bash
sudo nano /etc/nginx/sites-available/restaurant
# Изменить: client_max_body_size 100M;
sudo nginx -t && sudo systemctl reload nginx
```

