#!/bin/bash
# Скрипт для установки и настройки nginx

echo "=== УСТАНОВКА И НАСТРОЙКА NGINX ==="
echo ""

# Проверяем, установлен ли nginx
if ! command -v nginx &> /dev/null; then
    echo "1. Устанавливаю nginx..."
    sudo apt update
    sudo apt install -y nginx
else
    echo "1. ✅ nginx уже установлен"
    nginx -v
fi

echo ""

# Копируем конфигурацию
echo "2. Копирую конфигурацию nginx..."
sudo cp nginx-excalib.conf /etc/nginx/sites-available/excalib.ru

# Создаем симлинк
echo "3. Активирую конфигурацию..."
if [ -L /etc/nginx/sites-enabled/excalib.ru ]; then
    echo "   Симлинк уже существует"
else
    sudo ln -s /etc/nginx/sites-available/excalib.ru /etc/nginx/sites-enabled/excalib.ru
    echo "   ✅ Симлинк создан"
fi

# Удаляем дефолтную конфигурацию (если есть)
if [ -L /etc/nginx/sites-enabled/default ]; then
    echo "4. Удаляю дефолтную конфигурацию..."
    sudo rm /etc/nginx/sites-enabled/default
    echo "   ✅ Удалено"
else
    echo "4. Дефолтная конфигурация не найдена"
fi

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
    echo "7. Проверяю статус nginx..."
    sudo systemctl status nginx --no-pager -l | head -10
    echo ""
    echo "=== ГОТОВО ==="
    echo ""
    echo "✅ nginx настроен для домена excalib.ru"
    echo ""
    echo "Проверьте:"
    echo "  - Откройте в браузере: http://excalib.ru"
    echo "  - Логи nginx: sudo tail -f /var/log/nginx/excalib-access.log"
    echo "  - Ошибки: sudo tail -f /var/log/nginx/excalib-error.log"
    echo ""
    echo "Для настройки SSL (HTTPS):"
    echo "  sudo apt install -y certbot python3-certbot-nginx"
    echo "  sudo certbot --nginx -d excalib.ru -d www.excalib.ru"
else
    echo "   ❌ ОШИБКА в конфигурации nginx!"
    echo "   Проверьте файл: /etc/nginx/sites-available/excalib.ru"
    exit 1
fi


