#!/bin/bash
# Скрипт для диагностики проблем с nginx

echo "=== ДИАГНОСТИКА NGINX ==="
echo ""

# Проверяем конфигурацию
echo "1. Проверка конфигурации nginx:"
sudo nginx -t 2>&1
echo ""

# Проверяем логи
echo "2. Последние логи nginx:"
sudo journalctl -u nginx.service -n 30 --no-pager
echo ""

# Проверяем активные конфигурации
echo "3. Активные конфигурации:"
ls -la /etc/nginx/sites-enabled/
echo ""

# Проверяем на дубликаты default_server
echo "4. Проверка на дубликаты default_server:"
grep -r "default_server" /etc/nginx/sites-enabled/ 2>/dev/null
echo ""

# Проверяем синтаксис всех конфигураций
echo "5. Проверка синтаксиса конфигураций:"
for config in /etc/nginx/sites-enabled/*; do
    if [ -f "$config" ]; then
        echo "   Проверяю $(basename $config)..."
        sudo nginx -t -c "$config" 2>&1 | head -5
    fi
done
echo ""

# Проверяем порт 80
echo "6. Проверка порта 80:"
sudo netstat -tlnp | grep :80
echo ""

echo "=== РЕКОМЕНДАЦИИ ==="
echo "Если есть ошибки в конфигурации, исправьте их"
echo "Если порт 80 занят, найдите процесс: sudo lsof -i :80"


