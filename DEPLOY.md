# Инструкция по деплою проекта

## Подготовка к деплою

### 1. Очистка проекта

Выполните скрипт для очистки временных файлов:

```powershell
.\clean-for-deploy.ps1
```

Этот скрипт удалит:
- `.NET build` файлы (bin, obj)
- React build файлы
- node_modules (опционально)
- Временные файлы

### 2. Установка зависимостей

```powershell
cd Backend\ClientApp
npm install
```

### 3. Сборка React приложения

```powershell
npm run build
```

### 4. Подготовка к деплою

```powershell
cd ..\..
.\prepare-deploy.ps1
```

Этот скрипт:
- Копирует React build в `Backend\wwwroot\build`
- Копирует JSON файлы из public
- Создает production build в `Backend\publish`

## Деплой на сервер

### Вариант 1: Прямой деплой

1. Скопируйте содержимое папки `Backend\publish` на сервер
2. Установите .NET 8.0 Runtime на сервере
3. Настройте переменную окружения:
   ```bash
   export ASPNETCORE_ENVIRONMENT=Production
   ```
4. Запустите приложение:
   ```bash
   dotnet Backend.dll
   ```

### Вариант 2: Через веб-сервер (Nginx/IIS)

#### Nginx

1. Установите Nginx
2. Настройте проксирование:

```nginx
server {
    listen 80;
    server_name yourdomain.com;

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

    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

3. Настройте systemd service для автоматического запуска:

```ini
[Unit]
Description=Restaurant Website
After=network.target

[Service]
Type=notify
WorkingDirectory=/path/to/publish
ExecStart=/usr/bin/dotnet /path/to/publish/Backend.dll
Restart=always
RestartSec=10
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=DOTNET_PRINT_TELEMETRY_MESSAGE=false

[Install]
WantedBy=multi-user.target
```

#### IIS

1. Установите .NET 8.0 Hosting Bundle
2. Создайте сайт в IIS
3. Настройте URL Rewrite для проксирования `/api/*` на `http://localhost:5000`
4. Настройте переменную окружения `ASPNETCORE_ENVIRONMENT=Production`

## Настройка CORS

В production режиме CORS настроен для работы с любыми доменами. Если нужно ограничить доступ, отредактируйте `Backend/Program.cs`:

```csharp
// В production разрешаем только конкретные домены
policy.WithOrigins("https://yourdomain.com", "https://www.yourdomain.com")
      .AllowAnyMethod()
      .AllowAnyHeader()
      .AllowCredentials();
```

## Проверка после деплоя

1. Проверьте, что API работает: `https://yourdomain.com/api/files/list`
2. Проверьте, что главная страница загружается
3. Проверьте, что админ-панель работает
4. Проверьте сохранение данных через админ-панель

## Структура файлов после деплоя

```
Backend/publish/
├── Backend.dll
├── Backend.runtimeconfig.json
├── wwwroot/
│   └── build/          # React приложение
│       ├── index.html
│       ├── static/
│       ├── menu.json
│       ├── categories.json
│       ├── reservations.json
│       ├── theme.json
│       └── photos.json
└── ... (другие .NET файлы)
```

## Важные замечания

1. **JSON файлы**: Убедитесь, что JSON файлы (menu.json, photos.json и т.д.) скопированы в `wwwroot/build/`
2. **Права доступа**: Убедитесь, что приложение имеет права на запись в `wwwroot/` для сохранения JSON файлов
3. **HTTPS**: Настройте HTTPS для production окружения
4. **Бэкапы**: Регулярно делайте бэкапы JSON файлов из `wwwroot/build/`

