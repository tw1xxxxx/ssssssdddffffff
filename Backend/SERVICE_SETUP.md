# УСТАНОВКА SYSTEMD СЕРВИСА
============================

## Вариант 1: Автоматическая установка (рекомендуется)

```bash
cd /home/efwegewrgwekfqjn22/Backend
chmod +x INSTALL_SERVICE.sh
./INSTALL_SERVICE.sh
```

Скрипт автоматически:
- Соберет проект (если нужно)
- Скопирует service файл
- Настроит systemd
- Запустит сервис

## Вариант 2: Ручная установка

### Шаг 1: Соберите проект (если еще не собран)

```bash
cd /home/efwegewrgwekfqjn22/Backend
dotnet build --configuration Release
```

### Шаг 2: Скопируйте service файл

```bash
sudo cp restaurant.service /etc/systemd/system/restaurant.service
```

### Шаг 3: Настройте systemd

```bash
# Перезагрузите systemd
sudo systemctl daemon-reload

# Включите автозапуск
sudo systemctl enable restaurant

# Остановите старый процесс (если запущен)
pkill -f "dotnet run"
pkill -f "nohup dotnet"

# Запустите сервис
sudo systemctl start restaurant
```

### Шаг 4: Проверьте статус

```bash
sudo systemctl status restaurant
```

Должно показать `active (running)`.

## УПРАВЛЕНИЕ СЕРВИСОМ

```bash
# Просмотр логов в реальном времени
sudo journalctl -u restaurant -f

# Просмотр последних 100 строк логов
sudo journalctl -u restaurant -n 100

# Остановить сервис
sudo systemctl stop restaurant

# Запустить сервис
sudo systemctl start restaurant

# Перезапустить сервис
sudo systemctl restart restaurant

# Проверить статус
sudo systemctl status restaurant

# Отключить автозапуск
sudo systemctl disable restaurant

# Включить автозапуск
sudo systemctl enable restaurant
```

## РЕШЕНИЕ ПРОБЛЕМ

### Проблема: "Backend.dll not found"

Убедитесь, что проект собран:
```bash
cd /home/efwegewrgwekfqjn22/Backend
dotnet build --configuration Release
ls -la bin/Release/net8.0/Backend.dll
```

### Проблема: "Permission denied"

Проверьте права доступа:
```bash
ls -la /home/efwegewrgwekfqjn22/Backend/bin/Release/net8.0/Backend.dll
chmod 755 /home/efwegewrgwekfqjn22/Backend/bin/Release/net8.0/Backend.dll
```

### Проблема: Сервис не запускается

Проверьте логи:
```bash
sudo journalctl -u restaurant -n 50
```

### Проблема: Порт уже занят

Найдите процесс на порту 5000:
```bash
sudo lsof -i :5000
sudo netstat -tlnp | grep 5000
```

Остановите старый процесс:
```bash
pkill -f "dotnet run"
pkill -f "Backend.dll"
```

## АЛЬТЕРНАТИВНЫЙ SERVICE ФАЙЛ

Если основной service файл не работает, используйте `restaurant-alternative.service`:

```bash
sudo cp restaurant-alternative.service /etc/systemd/system/restaurant.service
sudo systemctl daemon-reload
sudo systemctl restart restaurant
```

Этот вариант использует `dotnet run` вместо прямого запуска DLL.

