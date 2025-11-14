#!/bin/bash
# Скрипт для установки systemd service

echo "=== УСТАНОВКА SYSTEMD СЕРВИСА ==="
echo ""

# Проверяем, что мы в правильной папке
if [ ! -f "Backend.csproj" ]; then
    echo "❌ ОШИБКА: Запустите скрипт из папки Backend"
    exit 1
fi

# Проверяем наличие собранного проекта
if [ ! -f "bin/Release/net8.0/Backend.dll" ]; then
    echo "⚠️  Backend.dll не найден. Собираю проект..."
    dotnet build --configuration Release
    if [ ! -f "bin/Release/net8.0/Backend.dll" ]; then
        echo "❌ ОШИБКА: Не удалось собрать проект"
        exit 1
    fi
    echo "✅ Проект собран"
fi

# Копируем service файл
echo "Копирую service файл..."
sudo cp restaurant.service /etc/systemd/system/restaurant.service

# Перезагружаем systemd
echo "Перезагружаю systemd..."
sudo systemctl daemon-reload

# Включаем автозапуск
echo "Включаю автозапуск..."
sudo systemctl enable restaurant

# Останавливаем текущий процесс (если запущен через nohup)
echo "Останавливаю старый процесс (если есть)..."
pkill -f "dotnet run" 2>/dev/null
pkill -f "nohup dotnet" 2>/dev/null

# Запускаем сервис
echo "Запускаю сервис..."
sudo systemctl start restaurant

# Ждем немного
sleep 2

# Проверяем статус
echo ""
echo "=== СТАТУС СЕРВИСА ==="
sudo systemctl status restaurant --no-pager

echo ""
echo "=== КОМАНДЫ ДЛЯ УПРАВЛЕНИЯ ==="
echo "Просмотр логов:     sudo journalctl -u restaurant -f"
echo "Остановить:         sudo systemctl stop restaurant"
echo "Запустить:          sudo systemctl start restaurant"
echo "Перезапустить:      sudo systemctl restart restaurant"
echo "Статус:             sudo systemctl status restaurant"
echo "Отключить автозапуск: sudo systemctl disable restaurant"

