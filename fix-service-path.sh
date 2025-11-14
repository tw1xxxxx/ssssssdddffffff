#!/bin/bash

# Скрипт для исправления пути в systemd service

echo "🔧 Исправление пути в systemd service..."
echo ""

# Проверяем текущий service файл
SERVICE_FILE="/etc/systemd/system/kestrel-deploy-guide.service"

if [ ! -f "$SERVICE_FILE" ]; then
    echo "❌ Service файл не найден: $SERVICE_FILE"
    echo "Ищем другие service файлы:"
    ls -la /etc/systemd/system/*.service 2>/dev/null | grep -v "^d"
    exit 1
fi

echo "📋 Текущая конфигурация:"
echo "-------------------"
grep -E "WorkingDirectory|ExecStart" "$SERVICE_FILE"
echo ""

# Показываем текущий путь
CURRENT_WORK_DIR=$(grep "WorkingDirectory" "$SERVICE_FILE" | awk '{print $2}')
CURRENT_EXEC=$(grep "ExecStart" "$SERVICE_FILE" | awk '{print $3}')

echo "Текущий WorkingDirectory: $CURRENT_WORK_DIR"
echo "Текущий ExecStart: $CURRENT_EXEC"
echo ""

# Ищем правильный путь
echo "🔍 Ищем Backend.dll на сервере..."
FOUND_DLL=$(find /home -name "Backend.dll" 2>/dev/null | head -1)

if [ -z "$FOUND_DLL" ]; then
    echo "❌ Backend.dll не найден!"
    echo ""
    echo "Проверьте:"
    echo "1. Что проект собран: cd /home/ewgwegbergerfdfer/Backend && dotnet publish -c Release -o ./publish"
    echo "2. Что publish папка существует"
    exit 1
fi

echo "✅ Найден Backend.dll: $FOUND_DLL"
echo ""

# Определяем правильные пути
CORRECT_WORK_DIR=$(dirname "$FOUND_DLL")
CORRECT_EXEC="$FOUND_DLL"

echo "📝 Правильные пути:"
echo "WorkingDirectory: $CORRECT_WORK_DIR"
echo "ExecStart: /usr/bin/dotnet $CORRECT_EXEC"
echo ""

read -p "Изменить service файл? (y/N): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Отменено."
    exit 0
fi

# Создаем бэкап
BACKUP_FILE="${SERVICE_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
sudo cp "$SERVICE_FILE" "$BACKUP_FILE"
echo "✅ Бэкап создан: $BACKUP_FILE"

# Исправляем пути
sudo sed -i "s|WorkingDirectory=.*|WorkingDirectory=$CORRECT_WORK_DIR|g" "$SERVICE_FILE"
sudo sed -i "s|ExecStart=.*dotnet.*Backend.dll|ExecStart=/usr/bin/dotnet $CORRECT_EXEC|g" "$SERVICE_FILE"

echo "✅ Пути обновлены!"
echo ""

# Показываем новую конфигурацию
echo "📋 Новая конфигурация:"
echo "-------------------"
grep -E "WorkingDirectory|ExecStart" "$SERVICE_FILE"
echo ""

# Перезагружаем systemd
echo "🔄 Перезагрузка systemd..."
sudo systemctl daemon-reload

# Перезапускаем service
echo "🔄 Перезапуск service..."
sudo systemctl restart kestrel-deploy-guide.service

sleep 2

# Проверяем статус
echo ""
echo "📊 Статус service:"
echo "-------------------"
sudo systemctl status kestrel-deploy-guide.service --no-pager | head -15

echo ""
echo "💡 Если service все еще не работает, проверьте логи:"
echo "   sudo journalctl -u kestrel-deploy-guide.service -n 50"

