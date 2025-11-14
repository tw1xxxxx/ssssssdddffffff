# Быстрое исправление service

## Проблема
Service не запускается, путь указывает на `bin/Release/net8.0/` вместо `publish/`

## Быстрое решение

### 1. Проверить что publish папка существует

```bash
# Проверить наличие publish
ls -la /home/ewgwegbergerfdfer/Backend/publish/Backend.dll
```

Если файла нет, собрать production версию:
```bash
cd /home/ewgwegbergerfdfer/Backend
dotnet publish -c Release -o ./publish
```

### 2. Исправить service файл

```bash
sudo nano /etc/systemd/system/kestrel-deploy-guide.service
```

**Изменить:**
```ini
[Service]
WorkingDirectory=/home/ewgwegbergerfdfer/Backend/publish
ExecStart=/usr/bin/dotnet /home/ewgwegbergerfdfer/Backend/publish/Backend.dll
```

### 3. Применить изменения

```bash
sudo systemctl daemon-reload
sudo systemctl restart kestrel-deploy-guide.service
sudo systemctl status kestrel-deploy-guide.service
```

### 4. Проверить логи если не работает

```bash
sudo journalctl -u kestrel-deploy-guide.service -n 50
```

