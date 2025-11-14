# НАСТРОЙКА NGINX ДЛЯ EXCALIB.RU
================================

## Быстрая установка

```bash
cd /home/efwegewrgwekfqjn22/Backend
chmod +x INSTALL_NGINX.sh
./INSTALL_NGINX.sh
```

## Ручная установка

### Шаг 1: Установите nginx (если не установлен)

```bash
sudo apt update
sudo apt install -y nginx
```

### Шаг 2: Скопируйте конфигурацию

```bash
sudo cp nginx-excalib.conf /etc/nginx/sites-available/excalib.ru
```

### Шаг 3: Активируйте конфигурацию

```bash
sudo ln -s /etc/nginx/sites-available/excalib.ru /etc/nginx/sites-enabled/excalib.ru
```

### Шаг 4: Удалите дефолтную конфигурацию (опционально)

```bash
sudo rm /etc/nginx/sites-enabled/default
```

### Шаг 5: Проверьте конфигурацию

```bash
sudo nginx -t
```

### Шаг 6: Перезагрузите nginx

```bash
sudo systemctl reload nginx
```

### Шаг 7: Проверьте статус

```bash
sudo systemctl status nginx
```

## Настройка DNS

Убедитесь, что в настройках домена excalib.ru указаны A-записи:

```
A    @    IP_вашего_сервера
A    www  IP_вашего_сервера
```

## Настройка SSL (HTTPS)

После настройки nginx установите SSL сертификат:

```bash
# Установите certbot
sudo apt install -y certbot python3-certbot-nginx

# Получите сертификат
sudo certbot --nginx -d excalib.ru -d www.excalib.ru

# Автоматическое обновление (настроится автоматически)
```

Certbot автоматически обновит конфигурацию nginx для работы с HTTPS.

## Проверка работы

```bash
# Проверьте, что nginx слушает порт 80
sudo netstat -tlnp | grep :80

# Проверьте логи доступа
sudo tail -f /var/log/nginx/excalib-access.log

# Проверьте логи ошибок
sudo tail -f /var/log/nginx/excalib-error.log

# Проверьте из браузера
curl -I http://excalib.ru
```

## Управление nginx

```bash
# Перезапустить
sudo systemctl restart nginx

# Перезагрузить конфигурацию (без остановки)
sudo systemctl reload nginx

# Остановить
sudo systemctl stop nginx

# Запустить
sudo systemctl start nginx

# Статус
sudo systemctl status nginx
```

## Открытие портов в firewall

```bash
# Откройте порты 80 (HTTP) и 443 (HTTPS)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Проверьте статус firewall
sudo ufw status
```

## Решение проблем

### Проблема: "nginx: [emerg] bind() to 0.0.0.0:80 failed"

Порт 80 уже занят. Проверьте:
```bash
sudo lsof -i :80
sudo netstat -tlnp | grep :80
```

### Проблема: "502 Bad Gateway"

Приложение не запущено или не слушает порт 5000:
```bash
# Проверьте статус приложения
sudo systemctl status kestrel-deploy-guide.service

# Проверьте порт 5000
sudo netstat -tlnp | grep :5000
```

### Проблема: Сайт не открывается

1. Проверьте DNS:
```bash
nslookup excalib.ru
```

2. Проверьте логи nginx:
```bash
sudo tail -50 /var/log/nginx/excalib-error.log
```

3. Проверьте firewall:
```bash
sudo ufw status
```


