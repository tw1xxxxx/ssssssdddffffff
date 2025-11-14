# Где указывается путь для запуска проекта

## 1. Systemd Service (Ubuntu сервер) - основной путь запуска

### Файл: `/etc/systemd/system/restaurant.service`

```ini
[Service]
WorkingDirectory=/var/www/restaurant/Backend/publish  # ← Рабочая директория
ExecStart=/usr/bin/dotnet /var/www/restaurant/Backend/publish/Backend.dll  # ← Путь к DLL
```

**Где изменить:**
```bash
sudo nano /etc/systemd/system/restaurant.service
```

**Важные параметры:**
- `WorkingDirectory` - рабочая директория приложения
- `ExecStart` - команда и путь к исполняемому файлу
- `ASPNETCORE_URLS` - URL и порт для запуска

**После изменения:**
```bash
sudo systemctl daemon-reload
sudo systemctl restart restaurant.service
```

## 2. Nginx конфигурация - путь проксирования

### Файл: `/etc/nginx/sites-available/restaurant`

```nginx
location /api {
    proxy_pass http://localhost:5000;  # ← Порт приложения
    # ...
}

location / {
    proxy_pass http://localhost:5000;  # ← Порт приложения
    # ...
}
```

**Где изменить:**
```bash
sudo nano /etc/nginx/sites-available/restaurant
```

**После изменения:**
```bash
sudo nginx -t
sudo systemctl reload nginx
```

## 3. LaunchSettings.json (локальная разработка)

### Файл: `Backend/Properties/launchSettings.json`

```json
{
  "profiles": {
    "http": {
      "applicationUrl": "http://localhost:5000"  // ← URL для запуска
    },
    "https": {
      "applicationUrl": "https://localhost:7227;http://localhost:5000"  // ← URL для запуска
    }
  }
}
```

**Где изменить:**
Отредактируйте файл `Backend/Properties/launchSettings.json`

## 4. Program.cs - пути к файлам

### Файл: `Backend/Program.cs`

```csharp
// Путь к React приложению
var clientAppPath = Path.Combine(app.Environment.ContentRootPath, "ClientApp");

// Путь к build файлам
var buildPath = Path.Combine(app.Environment.ContentRootPath, "wwwroot", "build");
```

Эти пути определяются автоматически относительно `ContentRootPath`.

## 5. Environment Variables (переменные окружения)

### В systemd service:

```ini
[Service]
Environment=ASPNETCORE_URLS=http://localhost:5000  # ← Порт приложения
Environment=ASPNETCORE_ENVIRONMENT=Production
```

### Или через файл:

```bash
# Создать файл
sudo nano /etc/systemd/system/restaurant.service.d/override.conf

# Добавить:
[Service]
Environment=ASPNETCORE_URLS=http://localhost:8080
```

## Типичные сценарии изменения пути

### Сценарий 1: Изменить путь установки на сервере

**Было:** `/var/www/restaurant/Backend/publish`  
**Стало:** `/opt/restaurant/app`

**Шаги:**

1. Изменить systemd service:
```bash
sudo nano /etc/systemd/system/restaurant.service
```

Изменить:
```ini
WorkingDirectory=/opt/restaurant/app
ExecStart=/usr/bin/dotnet /opt/restaurant/app/Backend.dll
```

2. Перезагрузить service:
```bash
sudo systemctl daemon-reload
sudo systemctl restart restaurant.service
```

### Сценарий 2: Изменить порт приложения

**Было:** `http://localhost:5000`  
**Стало:** `http://localhost:8080`

**Шаги:**

1. Изменить systemd service:
```bash
sudo nano /etc/systemd/system/restaurant.service
```

Изменить:
```ini
Environment=ASPNETCORE_URLS=http://localhost:8080
```

2. Изменить Nginx:
```bash
sudo nano /etc/nginx/sites-available/restaurant
```

Изменить:
```nginx
proxy_pass http://localhost:8080;
```

3. Применить изменения:
```bash
sudo systemctl daemon-reload
sudo systemctl restart restaurant.service
sudo nginx -t && sudo systemctl reload nginx
```

### Сценарий 3: Изменить домен

**Шаги:**

1. Изменить Nginx:
```bash
sudo nano /etc/nginx/sites-available/restaurant
```

Изменить:
```nginx
server_name новый-домен.com www.новый-домен.com;
```

2. Применить:
```bash
sudo nginx -t && sudo systemctl reload nginx
```

## Проверка текущих путей

### Проверить systemd service:

```bash
# Показать конфигурацию service
sudo systemctl show restaurant.service | grep -E "WorkingDirectory|ExecStart"

# Или посмотреть файл
cat /etc/systemd/system/restaurant.service
```

### Проверить Nginx:

```bash
# Показать активную конфигурацию
sudo nginx -T | grep -A 5 "proxy_pass"

# Или посмотреть файл
cat /etc/nginx/sites-available/restaurant
```

### Проверить запущенное приложение:

```bash
# Проверить на каком порту работает
sudo netstat -tlnp | grep dotnet

# Или
sudo ss -tlnp | grep dotnet
```

## Структура путей на сервере

```
/var/www/restaurant/              # Корневая папка проекта
└── Backend/
    └── publish/                  # ← WorkingDirectory в systemd
        ├── Backend.dll           # ← ExecStart в systemd
        ├── Backend.runtimeconfig.json
        └── wwwroot/
            └── build/            # React приложение
                ├── index.html
                └── static/
```

## Быстрая справка

### Изменить путь в systemd:
```bash
sudo nano /etc/systemd/system/restaurant.service
# Изменить WorkingDirectory и ExecStart
sudo systemctl daemon-reload
sudo systemctl restart restaurant.service
```

### Изменить порт:
```bash
# 1. Systemd service
sudo nano /etc/systemd/system/restaurant.service
# Изменить ASPNETCORE_URLS

# 2. Nginx
sudo nano /etc/nginx/sites-available/restaurant
# Изменить proxy_pass

# 3. Применить
sudo systemctl daemon-reload
sudo systemctl restart restaurant.service
sudo nginx -t && sudo systemctl reload nginx
```

### Проверить что работает:
```bash
# Проверить service
sudo systemctl status restaurant.service

# Проверить порт
sudo netstat -tlnp | grep :5000

# Проверить логи
sudo journalctl -u restaurant.service -n 50
```

