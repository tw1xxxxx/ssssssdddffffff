# Исправление ошибки запуска systemd service

## Проблема

Service не запускается с ошибкой:
- `status=1/FAILURE`
- `activating (auto-restart)`
- Путь указывает на `bin/Release/net8.0/Backend.dll` вместо `publish/Backend.dll`

## Причина

В service файле указан неправильный путь - используется путь для разработки (`bin/Release`), а нужен путь для production (`publish`).

## Решение

### Вариант 1: Автоматическое исправление (рекомендуется)

```bash
# Скопировать скрипт на сервер и запустить
chmod +x fix-service-path.sh
sudo ./fix-service-path.sh
```

Скрипт:
- Найдет правильный путь к Backend.dll
- Обновит service файл
- Перезагрузит systemd
- Перезапустит service

### Вариант 2: Ручное исправление

#### 1. Найти правильный путь к Backend.dll

```bash
# Ищем Backend.dll
find /home -name "Backend.dll" 2>/dev/null
```

Обычно должен быть в:
- `/home/ewgwegbergerfdfer/Backend/publish/Backend.dll` (production)
- Или `/home/ewgwegbergerfdfer/Backend/bin/Release/net8.0/Backend.dll` (development)

#### 2. Открыть service файл

```bash
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
```

#### 3. Изменить пути

**Было (неправильно):**
```ini
WorkingDirectory=/home/ewgwegbergerfdfer/Backend/bin/Release/net8.0
ExecStart=/usr/bin/dotnet /home/ewgwegbergerfdfer/Backend/bin/Release/net8.0/Backend.dll
```

**Должно быть (правильно для production):**
```ini
WorkingDirectory=/home/ewgwegbergerfdfer/Backend/publish
ExecStart=/usr/bin/dotnet /home/ewgwegbergerfdfer/Backend/publish/Backend.dll
```

#### 4. Применить изменения

```bash
# Перезагрузить systemd
sudo systemctl daemon-reload

# Перезапустить service
sudo systemctl restart kestrel-deploy-guide.service

# Проверить статус
sudo systemctl status kestrel-deploy-guide.service
```

## Если publish папки нет

Нужно собрать production версию:

```bash
# Перейти в папку проекта
cd /home/ewgwegbergerfdfer/Backend

# Собрать production версию
dotnet publish -c Release -o ./publish

# Проверить что файл создан
ls -la publish/Backend.dll
```

## Проверка логов для диагностики

```bash
# Посмотреть последние логи
sudo journalctl -u kestrel-deploy-guide.service -n 50

# Или в реальном времени
sudo journalctl -u kestrel-deploy-guide.service -f
```

## Типичные ошибки и решения

### Ошибка: "No such file or directory"

**Причина:** Неправильный путь к Backend.dll

**Решение:**
```bash
# Найти правильный путь
find /home -name "Backend.dll"

# Обновить service файл с правильным путем
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service
```

### Ошибка: "Permission denied"

**Причина:** Неправильные права доступа

**Решение:**
```bash
# Установить правильные права
sudo chown -R www-data:www-data /home/ewgwegbergerfdfer/Backend
sudo chmod -R 755 /home/ewgwegbergerfdfer/Backend
```

### Ошибка: ".NET не найден"

**Причина:** .NET не установлен или не в PATH

**Решение:**
```bash
# Проверить установку .NET
dotnet --version

# Если не установлен, установить
wget https://packages.microsoft.com/config/ubuntu/18.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
sudo apt-get update
sudo apt-get install -y dotnet-sdk-8.0
```

## Правильная конфигурация service для production

```ini
[Unit]
Description=Restaurant Website Backend
After=network.target

[Service]
Type=notify
WorkingDirectory=/home/ewgwegbergerfdfer/Backend/publish
ExecStart=/usr/bin/dotnet /home/ewgwegbergerfdfer/Backend/publish/Backend.dll
Restart=always
RestartSec=10
KillSignal=SIGINT
SyslogIdentifier=restaurant-backend
User=www-data
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=DOTNET_PRINT_TELEMETRY_MESSAGE=false
Environment=ASPNETCORE_URLS=http://localhost:5000

[Install]
WantedBy=multi-user.target
```

## Быстрая команда для исправления

Если знаете правильный путь:

```bash
# Исправить WorkingDirectory
sudo sed -i 's|WorkingDirectory=.*|WorkingDirectory=/home/ewgwegbergerfdfer/Backend/publish|g' /etc/systemd/system/kestrel-deploy-guide.service

# Исправить ExecStart
sudo sed -i 's|ExecStart=.*Backend.dll|ExecStart=/usr/bin/dotnet /home/ewgwegbergerfdfer/Backend/publish/Backend.dll|g' /etc/systemd/system/kestrel-deploy-guide.service

# Применить
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service
sudo systemctl status kestrel-deploy-guide.service
```

