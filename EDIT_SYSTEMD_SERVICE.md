# Редактирование systemd service (демон конфиг)

## Где находится файл

### Основное расположение:
```bash
/etc/systemd/system/restaurant.service
```

## Как отредактировать

### 1. Открыть для редактирования

```bash
sudo nano /etc/systemd/system/restaurant.service
```

Или другой редактор:
```bash
sudo vi /etc/systemd/system/restaurant.service
sudo gedit /etc/systemd/system/restaurant.service
```

### 2. Типичная структура файла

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

### 3. После редактирования

```bash
# Перезагрузить конфигурацию systemd
sudo systemctl daemon-reload

# Перезапустить service
sudo systemctl restart restaurant.service

# Проверить статус
sudo systemctl status restaurant.service
```

## Основные параметры для изменения

### WorkingDirectory - рабочая директория
```ini
WorkingDirectory=/var/www/restaurant/Backend/publish
```
**Что делает:** Указывает где находится приложение

### ExecStart - команда запуска
```ini
ExecStart=/usr/bin/dotnet /var/www/restaurant/Backend/publish/Backend.dll
```
**Что делает:** Команда для запуска приложения

### ASPNETCORE_URLS - порт приложения
```ini
Environment=ASPNETCORE_URLS=http://localhost:5000
```
**Что делает:** Указывает на каком порту запускать приложение

### User - пользователь для запуска
```ini
User=www-data
```
**Что делает:** От какого пользователя запускать приложение

## Быстрое редактирование

### Полная последовательность команд:

```bash
# 1. Открыть для редактирования
sudo nano /etc/systemd/system/restaurant.service

# 2. После редактирования - перезагрузить systemd
sudo systemctl daemon-reload

# 3. Перезапустить service
sudo systemctl restart restaurant.service

# 4. Проверить что работает
sudo systemctl status restaurant.service
```

## Типичные изменения

### Изменить путь к приложению:

```ini
# Было:
WorkingDirectory=/var/www/restaurant/Backend/publish
ExecStart=/usr/bin/dotnet /var/www/restaurant/Backend/publish/Backend.dll

# Стало:
WorkingDirectory=/opt/restaurant/app
ExecStart=/usr/bin/dotnet /opt/restaurant/app/Backend.dll
```

### Изменить порт:

```ini
# Было:
Environment=ASPNETCORE_URLS=http://localhost:5000

# Стало:
Environment=ASPNETCORE_URLS=http://localhost:8080
```

### Изменить пользователя:

```ini
# Было:
User=www-data

# Стало:
User=root
# или
User=your-username
```

## Проверка текущей конфигурации

### Посмотреть файл:
```bash
cat /etc/systemd/system/restaurant.service
```

### Посмотреть только важные параметры:
```bash
sudo systemctl show restaurant.service | grep -E "WorkingDirectory|ExecStart|User|Environment"
```

### Посмотреть все переменные окружения:
```bash
sudo systemctl show restaurant.service | grep Environment
```

## Безопасное редактирование (с бэкапом)

```bash
# 1. Создать бэкап
sudo cp /etc/systemd/system/restaurant.service /etc/systemd/system/restaurant.service.backup

# 2. Редактировать
sudo nano /etc/systemd/system/restaurant.service

# 3. Проверить синтаксис (systemd проверит автоматически при daemon-reload)
sudo systemctl daemon-reload

# 4. Если что-то не так, восстановить бэкап
sudo cp /etc/systemd/system/restaurant.service.backup /etc/systemd/system/restaurant.service
sudo systemctl daemon-reload
sudo systemctl restart restaurant.service
```

## Полезные команды

```bash
# Показать полную конфигурацию service
sudo systemctl show restaurant.service

# Показать только переменные окружения
sudo systemctl show restaurant.service --property=Environment

# Перезагрузить конфигурацию
sudo systemctl daemon-reload

# Перезапустить service
sudo systemctl restart restaurant.service

# Проверить статус
sudo systemctl status restaurant.service

# Посмотреть логи
sudo journalctl -u restaurant.service -n 50
```

## Если файл не существует

Создайте его:

```bash
sudo nano /etc/systemd/system/restaurant.service
```

Вставьте базовую конфигурацию (см. выше) и сохраните.

