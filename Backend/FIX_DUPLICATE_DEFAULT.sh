#!/bin/bash
# Скрипт для исправления дубликата default_server

echo "=== ИСПРАВЛЕНИЕ ДУБЛИКАТА DEFAULT_SERVER ==="
echo ""

# Ищем все конфигурации с default_server
echo "1. Ищу все конфигурации с default_server:"
grep -r "default_server" /etc/nginx/sites-enabled/ 2>/dev/null
echo ""

# Показываем все активные конфигурации
echo "2. Активные конфигурации:"
ls -la /etc/nginx/sites-enabled/
echo ""

# Удаляем default_server из всех конфигураций кроме default-ip
echo "3. Удаляю default_server из всех конфигураций кроме default-ip..."

for config in /etc/nginx/sites-enabled/*; do
    if [ -f "$config" ] && [ "$(basename $config)" != "default-ip" ]; then
        if grep -q "default_server" "$config"; then
            echo "   Удаляю default_server из $(basename $config)..."
            sudo sed -i 's/ listen 80 default_server;/ listen 80;/g' "$config"
            sudo sed -i 's/ listen \[::\]:80 default_server;/ listen [::]:80;/g' "$config"
            echo "   ✅ Исправлено"
        fi
    fi
done

# Убеждаемся, что default-ip имеет default_server
if [ -f /etc/nginx/sites-enabled/default-ip ]; then
    if ! grep -q "default_server" /etc/nginx/sites-enabled/default-ip; then
        echo "   Добавляю default_server в default-ip..."
        sudo sed -i 's/ listen 80;/ listen 80 default_server;/' /etc/nginx/sites-enabled/default-ip
        sudo sed -i 's/ listen \[::\]:80;/ listen [::]:80 default_server;/' /etc/nginx/sites-enabled/default-ip
        echo "   ✅ Добавлено"
    else
        echo "   ✅ default-ip уже имеет default_server"
    fi
fi

echo ""

# Проверяем конфигурацию
echo "4. Проверяю конфигурацию nginx..."
sudo nginx -t

if [ $? -eq 0 ]; then
    echo "   ✅ Конфигурация корректна"
    echo ""
    echo "5. Перезагружаю nginx..."
    sudo systemctl reload nginx
    echo "   ✅ nginx перезагружен"
    echo ""
    echo "=== ГОТОВО ==="
    echo ""
    echo "Проверьте:"
    echo "  - curl http://62.109.16.20"
    echo "  - Или откройте в браузере (очистите кэш!)"
else
    echo "   ❌ ОШИБКА в конфигурации!"
    echo ""
    echo "Показываю все default_server:"
    grep -r "default_server" /etc/nginx/sites-enabled/
    exit 1
fi


