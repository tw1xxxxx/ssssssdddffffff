#!/bin/bash

# Скрипт для проверки всех путей в конфигурации

echo "=========================================="
echo "🔍 Проверка всех путей в конфигурации"
echo "=========================================="
echo ""

# Проверка systemd service
echo "📋 Systemd Service:"
echo "-------------------"
if [ -f "/etc/systemd/system/kestrel-deploy-guide.service" ]; then
    echo "Файл: /etc/systemd/system/kestrel-deploy-guide.service"
    echo ""
    echo "WorkingDirectory:"
    grep "WorkingDirectory" /etc/systemd/system/kestrel-deploy-guide.service | sed 's/^/  /'
    echo ""
    echo "ExecStart:"
    grep "ExecStart" /etc/systemd/system/kestrel-deploy-guide.service | sed 's/^/  /'
    echo ""
    echo "ASPNETCORE_URLS:"
    grep "ASPNETCORE_URLS" /etc/systemd/system/kestrel-deploy-guide.service | sed 's/^/  /'
elif [ -f "/etc/systemd/system/restaurant.service" ]; then
    echo "Файл: /etc/systemd/system/restaurant.service"
    echo ""
    echo "WorkingDirectory:"
    grep "WorkingDirectory" /etc/systemd/system/restaurant.service | sed 's/^/  /'
    echo ""
    echo "ExecStart:"
    grep "ExecStart" /etc/systemd/system/restaurant.service | sed 's/^/  /'
    echo ""
    echo "ASPNETCORE_URLS:"
    grep "ASPNETCORE_URLS" /etc/systemd/system/restaurant.service | sed 's/^/  /'
else
    echo "⚠️  Service файл не найден!"
    echo "Ищем все .service файлы:"
    ls -la /etc/systemd/system/*.service 2>/dev/null | grep -v "^d" | awk '{print "  " $9}'
fi

echo ""
echo "=========================================="
echo "📋 Nginx конфигурация:"
echo "-------------------"
if [ -f "/etc/nginx/sites-available/excalib.ru" ]; then
    echo "Файл: /etc/nginx/sites-available/excalib.ru"
    echo ""
    echo "proxy_pass:"
    grep "proxy_pass" /etc/nginx/sites-available/excalib.ru | sed 's/^/  /'
elif [ -f "/etc/nginx/sites-available/restaurant" ]; then
    echo "Файл: /etc/nginx/sites-available/restaurant"
    echo ""
    echo "proxy_pass:"
    grep "proxy_pass" /etc/nginx/sites-available/restaurant | sed 's/^/  /'
else
    echo "⚠️  Nginx конфигурация не найдена!"
    echo "Ищем все конфигурации:"
    ls -la /etc/nginx/sites-available/ 2>/dev/null | grep -v "^d" | awk '{print "  " $9}'
fi

echo ""
echo "=========================================="
echo "🔍 Проверка существования путей:"
echo "-------------------"

# Проверить пути из systemd service
if [ -f "/etc/systemd/system/kestrel-deploy-guide.service" ]; then
    WORK_DIR=$(grep "WorkingDirectory" /etc/systemd/system/kestrel-deploy-guide.service | awk '{print $2}')
    EXEC_PATH=$(grep "ExecStart" /etc/systemd/system/kestrel-deploy-guide.service | awk '{print $3}')
elif [ -f "/etc/systemd/system/restaurant.service" ]; then
    WORK_DIR=$(grep "WorkingDirectory" /etc/systemd/system/restaurant.service | awk '{print $2}')
    EXEC_PATH=$(grep "ExecStart" /etc/systemd/system/restaurant.service | awk '{print $3}')
fi

if [ -n "$WORK_DIR" ]; then
    echo "WorkingDirectory: $WORK_DIR"
    if [ -d "$WORK_DIR" ]; then
        echo "  ✅ Папка существует"
    else
        echo "  ❌ Папка НЕ существует!"
    fi
fi

if [ -n "$EXEC_PATH" ]; then
    echo "ExecStart DLL: $EXEC_PATH"
    if [ -f "$EXEC_PATH" ]; then
        echo "  ✅ Файл существует"
    else
        echo "  ❌ Файл НЕ существует!"
        echo "  Ищем Backend.dll:"
        find /home -name "Backend.dll" 2>/dev/null | head -3 | sed 's/^/    /'
    fi
fi

echo ""
echo "=========================================="
echo "🌐 Проверка запущенных процессов:"
echo "-------------------"
echo "Процессы dotnet:"
ps aux | grep dotnet | grep -v grep | sed 's/^/  /'

echo ""
echo "Порты:"
netstat -tlnp 2>/dev/null | grep -E ":5000|:7227" | sed 's/^/  /' || ss -tlnp 2>/dev/null | grep -E ":5000|:7227" | sed 's/^/  /'

echo ""
echo "=========================================="
echo "📊 Статус service:"
echo "-------------------"
if systemctl is-active --quiet kestrel-deploy-guide.service 2>/dev/null; then
    systemctl status kestrel-deploy-guide.service --no-pager | head -10
elif systemctl is-active --quiet restaurant.service 2>/dev/null; then
    systemctl status restaurant.service --no-pager | head -10
else
    echo "⚠️  Service не запущен или не найден"
fi

echo ""
echo "=========================================="

