# Чеклист подготовки проекта к деплою

## ✅ Перед деплоем

### Локальная подготовка

- [ ] Запущен скрипт `.\deploy-prepare.ps1` или выполнены шаги вручную
- [ ] React приложение собрано (`Backend\ClientApp\build` существует)
- [ ] wwwroot подготовлен (`Backend\wwwroot\build` существует)
- [ ] .NET приложение опубликовано (`Backend\publish` существует)
- [ ] Архив создан (`Backend\restaurant-deploy.zip` существует, опционально)

### Проверка конфигурации

- [ ] `Backend\restaurant.service` содержит правильные пути
- [ ] `ASPNETCORE_ENVIRONMENT=Production` установлен в service файле
- [ ] Все JSON файлы (menu.json, categories.json и т.д.) присутствуют в wwwroot
- [ ] CORS настроен правильно для production домена (если нужно)

### Проверка файлов

- [ ] `Backend\publish\Backend.dll` существует
- [ ] `Backend\publish\wwwroot\build\index.html` существует
- [ ] Все статические файлы React присутствуют в `Backend\publish\wwwroot\build`

## ✅ На сервере

### Установка зависимостей

- [ ] .NET 8.0 Runtime установлен
- [ ] Nginx установлен и настроен
- [ ] systemd service создан и настроен

### Конфигурация

- [ ] Пути в `restaurant.service` соответствуют реальным путям на сервере
- [ ] Nginx конфигурация создана и активирована
- [ ] Права доступа установлены правильно
- [ ] Порт 5000 открыт в файрволе (если используется)

### Запуск

- [ ] systemd service запущен: `sudo systemctl start restaurant.service`
- [ ] service включен для автозапуска: `sudo systemctl enable restaurant.service`
- [ ] Nginx перезагружен: `sudo systemctl reload nginx`
- [ ] Приложение доступно по HTTP

### Проверка работы

- [ ] Главная страница открывается
- [ ] API запросы работают (`/api/*`)
- [ ] Статические файлы загружаются
- [ ] Логи не показывают ошибок

## 📝 Полезные команды

### Проверка статуса
```bash
sudo systemctl status restaurant.service
sudo journalctl -u restaurant.service -f
sudo nginx -t
```

### Перезапуск
```bash
sudo systemctl restart restaurant.service
sudo systemctl reload nginx
```

### Просмотр логов
```bash
sudo journalctl -u restaurant.service -n 50
sudo tail -f /var/log/nginx/error.log
```

## 🔧 Решение проблем

### Приложение не запускается
1. Проверьте логи: `sudo journalctl -u restaurant.service -n 50`
2. Проверьте права доступа: `ls -la /var/www/restaurant/Backend/publish`
3. Проверьте .NET Runtime: `dotnet --version`

### Nginx возвращает 502
1. Проверьте, что приложение запущено: `sudo systemctl status restaurant.service`
2. Проверьте, что порт 5000 слушается: `sudo netstat -tlnp | grep 5000`
3. Проверьте Nginx конфигурацию: `sudo nginx -t`

### Статические файлы не загружаются
1. Проверьте путь в Nginx конфигурации
2. Проверьте права доступа: `sudo chmod -R 755 /var/www/restaurant/Backend/publish/wwwroot`
3. Проверьте, что файлы существуют: `ls -la /var/www/restaurant/Backend/publish/wwwroot/build`

