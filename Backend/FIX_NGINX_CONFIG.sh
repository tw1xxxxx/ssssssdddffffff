#!/bin/bash
# Скрипт для исправления конфигурации nginx

echo "=== ИСПРАВЛЕНИЕ КОНФИГУРАЦИИ NGINX ==="
echo ""

# Проверяем текущую конфигурацию
echo "1. Проверка текущих активных конфигураций:"
ls -la /etc/nginx/sites-enabled/
echo ""

# Отключаем дефолтную конфигурацию
echo "2. Отключаю дефолтную конфигурацию..."
if [ -L /etc/nginx/sites-enabled/default ]; then
    sudo rm /etc/nginx/sites-enabled/default
    echo "   ✅ Дефолтная конфигурация отключена"
else
    echo "   ℹ️  Дефолтная конфигурация уже отключена"
fi
echo ""

# Проверяем конфигурацию для traktir-tbilisi.ru
echo "3. Проверка конфигурации для traktir-tbilisi.ru..."
if [ -f /etc/nginx/sites-available/traktir-tbilisi.ru ]; then
    echo "   ✅ Файл конфигурации существует"
    
    # Проверяем, что proxy_pass указывает на localhost, а не на IP
    if grep -q "62.109.16.20:5000" /etc/nginx/sites-available/traktir-tbilisi.ru; then
        echo "   ⚠️  Найден IP в proxy_pass, исправляю на localhost..."
        sudo sed -i 's|http://62.109.16.20:5000|http://127.0.0.1:5000|g' /etc/nginx/sites-available/traktir-tbilisi.ru
        echo "   ✅ Исправлено"
    else
        echo "   ✅ proxy_pass настроен правильно"
    fi
else
    echo "   ❌ Файл конфигурации не найден"
    echo "   Создаю конфигурацию..."
    
    sudo tee /etc/nginx/sites-available/traktir-tbilisi.ru > /dev/null << 'EOF'
server {
    listen 80;
    server_name traktir-tbilisi.ru www.traktir-tbilisi.ru;

    # Логи
    access_log /var/log/nginx/traktir-access.log;
    error_log /var/log/nginx/traktir-error.log;

    # Максимальный размер загружаемых файлов
    client_max_body_size 10M;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Таймауты
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Кэширование статических файлов
    location ~* \.(jpg|jpeg|png|gif|ico|css|js|svg|woff|woff2|ttf|eot)$ {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
EOF
    echo "   ✅ Конфигурация создана"
fi
echo ""

# Активируем конфигурацию
echo "4. Активирую конфигурацию..."
if [ ! -L /etc/nginx/sites-enabled/traktir-tbilisi.ru ]; then
    sudo ln -s /etc/nginx/sites-available/traktir-tbilisi.ru /etc/nginx/sites-enabled/traktir-tbilisi.ru
    echo "   ✅ Конфигурация активирована"
else
    echo "   ℹ️  Конфигурация уже активирована"
fi
echo ""

# Проверяем конфигурацию
echo "5. Проверяю конфигурацию nginx..."
sudo nginx -t

if [ $? -eq 0 ]; then
    echo "   ✅ Конфигурация корректна"
    echo ""
    echo "6. Перезагружаю nginx..."
    sudo systemctl reload nginx
    echo "   ✅ nginx перезагружен"
    echo ""
    echo "=== ГОТОВО ==="
    echo ""
    echo "Проверьте:"
    echo "  - По IP: http://62.109.16.20 (должен проксировать на порт 5000)"
    echo "  - Логи: sudo tail -f /var/log/nginx/traktir-access.log"
    echo ""
    echo "ВАЖНО: Для работы по домену настройте DNS:"
    echo "  A-запись: @ -> 62.109.16.20"
    echo "  A-запись: www -> 62.109.16.20"
else
    echo "   ❌ ОШИБКА в конфигурации!"
    exit 1
fi


