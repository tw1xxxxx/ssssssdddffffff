#!/bin/bash
# Скрипт для исправления проблем с systemd сервисом

echo "=== ИСПРАВЛЕНИЕ SYSTEMD СЕРВИСА ==="
echo ""

# Останавливаем проблемный сервис
echo "1. Останавливаю старый сервис..."
sudo systemctl stop kestrel-deploy-guide.service 2>/dev/null || true
sudo systemctl disable kestrel-deploy-guide.service 2>/dev/null || true

# Проверяем, что проект собран
echo "2. Проверяю сборку проекта..."
if [ ! -f "bin/Release/net8.0/Backend.dll" ]; then
    echo "   Собираю проект..."
    dotnet build --configuration Release
    if [ ! -f "bin/Release/net8.0/Backend.dll" ]; then
        echo "   ❌ ОШИБКА: Не удалось собрать проект"
        exit 1
    fi
fi
echo "   ✅ Backend.dll найден"

# Копируем исправленный service файл
echo "3. Устанавливаю исправленный service файл..."
sudo cp restaurant-fixed.service /etc/systemd/system/restaurant.service

# Перезагружаем systemd
echo "4. Перезагружаю systemd..."
sudo systemctl daemon-reload

# Включаем автозапуск
echo "5. Включаю автозапуск..."
sudo systemctl enable restaurant

# Останавливаем старые процессы
echo "6. Останавливаю старые процессы..."
pkill -f "dotnet run" 2>/dev/null || true
pkill -f "nohup dotnet" 2>/dev/null || true
sleep 2

# Запускаем сервис
echo "7. Запускаю сервис..."
sudo systemctl start restaurant

# Ждем немного
sleep 3

# Проверяем статус
echo ""
echo "=== СТАТУС СЕРВИСА ==="
sudo systemctl status restaurant --no-pager -l

echo ""
echo "=== КОМАНДЫ ==="
echo "Логи: sudo journalctl -u restaurant -f"
echo "Статус: sudo systemctl status restaurant"


