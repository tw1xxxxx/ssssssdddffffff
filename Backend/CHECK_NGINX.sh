#!/bin/bash
# Скрипт для проверки и исправления nginx

echo "=== ДИАГНОСТИКА NGINX ==="
echo ""

# Проверяем активные конфигурации
echo "1. Активные конфигурации nginx:"
ls -la /etc/nginx/sites-enabled/
echo ""

# Проверяем дефолтную конфигурацию
echo "2. Проверка дефолтной конфигурации:"
if [ -L /etc/nginx/sites-enabled/default ]; then
    echo "   ⚠️  Дефолтная конфигурация ВСЕ ЕЩЕ АКТИВНА!"
    echo "   Удаляю..."
    sudo rm /etc/nginx/sites-enabled/default
    echo "   ✅ Удалено"
else
    echo "   ✅ Дефолтная конфигурация отключена"
fi
echo ""

# Проверяем конфигурацию для traktir-tbilisi.ru
echo "3. Проверка конфигурации traktir-tbilisi.ru:"
if [ -f /etc/nginx/sites-available/traktir-tbilisi.ru ]; then
    echo "   ✅ Файл существует"
    
    # Проверяем proxy_pass
    if grep -q "proxy_pass http://127.0.0.1:5000" /etc/nginx/sites-available/traktir-tbilisi.ru; then
        echo "   ✅ proxy_pass настроен правильно (127.0.0.1:5000)"
    else
        echo "   ⚠️  proxy_pass не настроен правильно"
        echo "   Текущий proxy_pass:"
        grep "proxy_pass" /etc/nginx/sites-available/traktir-tbilisi.ru | head -1
    fi
    
    # Проверяем, активна ли конфигурация
    if [ -L /etc/nginx/sites-enabled/traktir-tbilisi.ru ]; then
        echo "   ✅ Конфигурация активирована"
    else
        echo "   ⚠️  Конфигурация НЕ активирована!"
        echo "   Активирую..."
        sudo ln -s /etc/nginx/sites-available/traktir-tbilisi.ru /etc/nginx/sites-enabled/traktir-tbilisi.ru
        echo "   ✅ Активирована"
    fi
else
    echo "   ❌ Файл конфигурации не найден!"
fi
echo ""

# Создаем конфигурацию для IP (default_server)
echo "4. Создаю конфигурацию для работы по IP..."
sudo tee /etc/nginx/sites-available/default-ip > /dev/null << 'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    access_log /var/log/nginx/default-ip-access.log;
    error_log /var/log/nginx/default-ip-error.log;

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
        
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    location ~* \.(jpg|jpeg|png|gif|ico|css|js|svg|woff|woff2|ttf|eot)$ {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# Активируем конфигурацию для IP
if [ ! -L /etc/nginx/sites-enabled/default-ip ]; then
    sudo ln -s /etc/nginx/sites-available/default-ip /etc/nginx/sites-enabled/default-ip
    echo "   ✅ Конфигурация для IP создана и активирована"
else
    echo "   ✅ Конфигурация для IP уже существует"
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
    echo "  - Логи: sudo tail -f /var/log/nginx/default-ip-access.log"
    echo ""
    echo "Если все еще видите дефолтную страницу:"
    echo "  1. Очистите кэш браузера (Ctrl+Shift+Delete)"
    echo "  2. Попробуйте в режиме инкогнито"
    echo "  3. Проверьте: curl http://62.109.16.20"
else
    echo "   ❌ ОШИБКА в конфигурации!"
    exit 1
fi


