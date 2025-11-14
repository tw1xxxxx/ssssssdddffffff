#!/bin/bash
# Скрипт для диагностики проблем с systemd сервисом

echo "=== ДИАГНОСТИКА SYSTEMD СЕРВИСА ==="
echo ""

# Проверяем статус
echo "1. Статус сервиса:"
sudo systemctl status kestrel-deploy-guide.service --no-pager -l
echo ""

# Проверяем логи
echo "2. Последние логи сервиса:"
sudo journalctl -u kestrel-deploy-guide.service -n 50 --no-pager
echo ""

# Проверяем конфигурацию
echo "3. Конфигурация сервиса:"
sudo systemctl cat kestrel-deploy-guide.service
echo ""

# Проверяем, что файлы существуют
echo "4. Проверка файлов:"
if [ -f "/home/efwegewrgwekfqjn22/Backend/bin/Release/net8.0/Backend.dll" ]; then
    echo "   ✅ Backend.dll найден"
    ls -lh /home/efwegewrgwekfqjn22/Backend/bin/Release/net8.0/Backend.dll
else
    echo "   ❌ Backend.dll НЕ найден"
    echo "   Путь: /home/efwegewrgwekfqjn22/Backend/bin/Release/net8.0/Backend.dll"
fi
echo ""

# Проверяем .NET
echo "5. Проверка .NET:"
if command -v dotnet &> /dev/null; then
    echo "   ✅ dotnet найден: $(which dotnet)"
    dotnet --version
else
    echo "   ❌ dotnet не найден"
fi
echo ""

# Проверяем порт
echo "6. Проверка порта 5000:"
sudo netstat -tlnp | grep 5000 || echo "   Порт 5000 свободен"
echo ""

echo "=== РЕКОМЕНДАЦИИ ==="
echo "Если Type=notify в service файле, попробуйте изменить на Type=simple"
echo "Если путь к DLL неправильный, проверьте конфигурацию сервиса"


