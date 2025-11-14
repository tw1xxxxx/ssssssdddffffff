#!/bin/bash
# Скрипт для исправления дубликата default_server

echo "=== ИСПРАВЛЕНИЕ ДУБЛИКАТА DEFAULT_SERVER ==="
echo ""

# Показываем все конфигурации с default_server
echo "1. Найденные конфигурации с default_server:"
grep -rn "default_server" /etc/nginx/sites-enabled/ 2>/dev/null
echo ""

# Удаляем default_server из ВСЕХ конфигураций
echo "2. Удаляю default_server из всех конфигураций..."
for config in /etc/nginx/sites-enabled/*; do
    if [ -f "$config" ]; then
        config_name=$(basename "$config")
        echo "   Обрабатываю: $config_name"
        
        # Удаляем default_server из listen 80
        sudo sed -i 's/ listen 80 default_server;/ listen 80;/g' "$config"
        sudo sed -i 's/ listen 80 default_server;/ listen 80;/g' "$config"  # Повтор на случай разных пробелов
        sudo sed -i 's/listen 80 default_server;/listen 80;/g' "$config"
        
        # Удаляем default_server из listen [::]:80
        sudo sed -i 's/ listen \[::\]:80 default_server;/ listen [::]:80;/g' "$config"
        sudo sed -i 's/listen \[::\]:80 default_server;/listen [::]:80;/g' "$config"
        
        echo "   ✅ Обработано"
    fi
done
echo ""

# Добавляем default_server только в default-ip
echo "3. Добавляю default_server только в default-ip..."
if [ -f /etc/nginx/sites-enabled/default-ip ]; then
    # Проверяем, есть ли уже default_server
    if ! grep -q "default_server" /etc/nginx/sites-enabled/default-ip; then
        # Добавляем default_server к listen 80
        sudo sed -i 's/listen 80;/listen 80 default_server;/' /etc/nginx/sites-enabled/default-ip
        sudo sed -i 's/listen \[::\]:80;/listen [::]:80 default_server;/' /etc/nginx/sites-enabled/default-ip
        echo "   ✅ default_server добавлен в default-ip"
    else
        echo "   ✅ default-ip уже имеет default_server"
    fi
else
    echo "   ⚠️  Файл default-ip не найден"
fi
echo ""

# Проверяем результат
echo "4. Проверяю результат:"
grep -rn "default_server" /etc/nginx/sites-enabled/ 2>/dev/null
echo ""

# Проверяем конфигурацию
echo "5. Проверяю конфигурацию nginx:"
sudo nginx -t

if [ $? -eq 0 ]; then
    echo "   ✅ Конфигурация корректна!"
    echo ""
    echo "6. Запускаю nginx..."
    sudo systemctl start nginx
    sleep 2
    sudo systemctl status nginx --no-pager -l | head -15
    echo ""
    echo "=== ГОТОВО ==="
    echo ""
    echo "Проверьте:"
    echo "  - curl http://62.109.16.20"
    echo "  - sudo systemctl status nginx"
else
    echo "   ❌ ОШИБКА в конфигурации!"
    echo ""
    echo "Показываю все default_server:"
    grep -rn "default_server" /etc/nginx/sites-enabled/ 2>/dev/null
    exit 1
fi


