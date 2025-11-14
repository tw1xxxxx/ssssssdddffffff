# Поиск правильного пути к проекту

## Проблема
Файл `Backend.dll` не найден по указанному пути.

## Решение

### 1. Найти где находится проект

```bash
# Найти все папки Backend
find /home -type d -name "Backend" 2>/dev/null

# Найти все Backend.dll файлы
find /home -name "Backend.dll" 2>/dev/null
```

### 2. Проверить структуру найденной папки

```bash
# Замените на найденный путь
cd /home/НАЙДЕННАЯ_ПАПКА/Backend

# Посмотреть структуру
ls -la

# Проверить есть ли publish
ls -la publish/
```

### 3. Если publish папки нет - собрать production версию

```bash
# Перейти в папку Backend
cd /home/ewgwegbergerfdfer/Backend
# или
cd /home/НАЙДЕННАЯ_ПАПКА/Backend

# Собрать production версию
dotnet publish -c Release -o ./publish

# Проверить что файл создан
ls -la publish/Backend.dll
```

### 4. Исправить service файл с правильным путем

```bash
# Открыть service файл
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
```

**Изменить на правильный путь:**
```ini
[Service]
WorkingDirectory=/home/ПРАВИЛЬНАЯ_ПАПКА/Backend/publish
ExecStart=/usr/bin/dotnet /home/ПРАВИЛЬНАЯ_ПАПКА/Backend/publish/Backend.dll
```

**Применить:**
```bash
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service
sudo systemctl status kestrel-deploy-guide.service
```

## Автоматический поиск

Используйте скрипт для автоматического поиска:

```bash
# Скопировать скрипт на сервер
chmod +x find-and-fix-service.sh
./find-and-fix-service.sh
```

Скрипт покажет:
- Где находится Backend.dll
- Правильные пути для service
- Нужно ли собрать publish

## Типичные расположения

Проект может быть в:
- `/home/ewgwegbergerfdfer/Backend/`
- `/home/username/Backend/`
- `/var/www/restaurant/Backend/`
- `/opt/restaurant/Backend/`

## Быстрая проверка

```bash
# Проверить все возможные места
ls -la /home/*/Backend/publish/Backend.dll 2>/dev/null
ls -la /home/*/Backend/bin/Release/*/Backend.dll 2>/dev/null
ls -la /var/www/*/Backend/publish/Backend.dll 2>/dev/null
```

