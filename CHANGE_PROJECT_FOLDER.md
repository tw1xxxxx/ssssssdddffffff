# Изменение путей после переименования папки проекта

## Места, где нужно изменить пути

### 1. Systemd Service (демон конфиг) - ОБЯЗАТЕЛЬНО

**Файл:** `/etc/systemd/system/kestrel-deploy-guide.service`

Или если вы переименовали service:
```bash
/etc/systemd/system/restaurant.service
# или
/etc/systemd/system/ваше-новое-имя.service
```

**Что изменить:**
```ini
[Service]
WorkingDirectory=/home/НОВАЯ_ПАПКА/Backend/publish  # ← Изменить путь
ExecStart=/usr/bin/dotnet /home/НОВАЯ_ПАПКА/Backend/publish/Backend.dll  # ← Изменить путь
```

**Команды:**
```bash
# 1. Открыть для редактирования
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
# или
sudo nano /etc/systemd/system/restaurant.service

# 2. Изменить пути WorkingDirectory и ExecStart

# 3. Перезагрузить systemd
sudo systemctl daemon-reload

# 4. Перезапустить service
sudo systemctl restart kestrel-deploy-guide.service
# или
sudo systemctl restart restaurant.service
```

### 2. Nginx конфигурация - проверить порт

**Файл:** `/etc/nginx/sites-available/excalib.ru`

**Что проверить:**
- Порт в `proxy_pass` должен совпадать с портом в systemd service (`ASPNETCORE_URLS`)

```nginx
location / {
    proxy_pass http://127.0.0.1:5000;  # ← Проверить что порт правильный
    # ...
}
```

**Команды:**
```bash
# 1. Открыть для редактирования
sudo nano /etc/nginx/sites-available/excalib.ru

# 2. Проверить порт в proxy_pass (должен совпадать с ASPNETCORE_URLS в service)

# 3. Проверить конфигурацию
sudo nginx -t

# 4. Перезагрузить Nginx
sudo systemctl reload nginx
```

### 3. Проверить имя service файла

Если вы переименовали папку проекта, возможно нужно переименовать и service:

```bash
# Посмотреть все service файлы
ls -la /etc/systemd/system/*.service

# Если нужно переименовать service
sudo mv /etc/systemd/system/kestrel-deploy-guide.service /etc/systemd/system/restaurant.service

# Перезагрузить systemd
sudo systemctl daemon-reload
```

## Полная последовательность после переименования папки

### Предположим, папка была: `/home/DeployGuide/DeployGuide`
### Стала: `/home/restaurant-website/Backend/publish`

### Шаг 1: Обновить systemd service

```bash
# Открыть service файл
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
```

Изменить:
```ini
[Service]
WorkingDirectory=/home/restaurant-website/Backend/publish
ExecStart=/usr/bin/dotnet /home/restaurant-website/Backend/publish/Backend.dll
# Остальное оставить как есть
```

Применить:
```bash
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service
sudo systemctl status kestrel-deploy-guide.service
```

### Шаг 2: Проверить Nginx (обычно не нужно менять, только порт)

```bash
# Проверить конфигурацию
sudo nano /etc/nginx/sites-available/excalib.ru
```

Убедиться что порт правильный:
```nginx
proxy_pass http://127.0.0.1:5000;  # Должен совпадать с ASPNETCORE_URLS в service
```

Применить:
```bash
sudo nginx -t
sudo systemctl reload nginx
```

### Шаг 3: Проверить что всё работает

```bash
# Проверить статус service
sudo systemctl status kestrel-deploy-guide.service

# Проверить логи
sudo journalctl -u kestrel-deploy-guide.service -n 50

# Проверить что приложение слушает на порту
sudo netstat -tlnp | grep :5000

# Проверить Nginx
sudo systemctl status nginx
```

## Быстрая проверка всех путей

### Создать скрипт для проверки:

```bash
#!/bin/bash
echo "=== Проверка systemd service ==="
cat /etc/systemd/system/kestrel-deploy-guide.service | grep -E "WorkingDirectory|ExecStart"

echo ""
echo "=== Проверка Nginx ==="
cat /etc/nginx/sites-available/excalib.ru | grep proxy_pass

echo ""
echo "=== Проверка запущенного процесса ==="
sudo netstat -tlnp | grep dotnet

echo ""
echo "=== Проверка статуса service ==="
sudo systemctl status kestrel-deploy-guide.service --no-pager | head -10
```

Сохранить как `check-paths.sh`, сделать исполняемым и запустить:
```bash
chmod +x check-paths.sh
./check-paths.sh
```

## Типичные ошибки после переименования

### Ошибка: "No such file or directory"

**Причина:** Неправильный путь в `WorkingDirectory` или `ExecStart`

**Решение:**
```bash
# Проверить что папка существует
ls -la /home/НОВАЯ_ПАПКА/Backend/publish

# Если не существует, найти правильный путь
find /home -name "Backend.dll" 2>/dev/null

# Обновить service с правильным путем
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service
```

### Ошибка: "Permission denied"

**Причина:** Неправильные права доступа к папке

**Решение:**
```bash
# Установить правильные права
sudo chown -R www-data:www-data /home/НОВАЯ_ПАПКА
sudo chmod -R 755 /home/НОВАЯ_ПАПКА
```

### Service не запускается

**Решение:**
```bash
# Посмотреть детальные логи
sudo journalctl -u kestrel-deploy-guide.service -n 100

# Проверить синтаксис service файла
sudo systemctl daemon-reload
sudo systemctl status kestrel-deploy-guide.service
```

## Чеклист после переименования папки

- [ ] Обновлен `WorkingDirectory` в systemd service
- [ ] Обновлен `ExecStart` в systemd service
- [ ] Выполнен `sudo systemctl daemon-reload`
- [ ] Service перезапущен и работает
- [ ] Проверен порт в Nginx конфигурации
- [ ] Nginx перезагружен
- [ ] Проверено что приложение отвечает на запросы
- [ ] Проверены логи на ошибки

## Пример для вашего случая

Если папка была `/home/DeployGuide/DeployGuide` и стала `/home/restaurant-website/Backend/publish`:

```bash
# 1. Обновить systemd service
sudo nano /etc/systemd/system/kestrel-deploy-guide.service

# Изменить:
# WorkingDirectory=/home/restaurant-website/Backend/publish
# ExecStart=/usr/bin/dotnet /home/restaurant-website/Backend/publish/Backend.dll

# 2. Применить
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service

# 3. Проверить
sudo systemctl status kestrel-deploy-guide.service
```

