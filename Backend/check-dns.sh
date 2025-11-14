#!/bin/bash
# Скрипт для проверки DNS настроек

DOMAIN="traktir-tbilisi.ru"

echo "=== ПРОВЕРКА DNS ДЛЯ $DOMAIN ==="
echo ""

# Получаем IP сервера
echo "1. IP-адрес вашего сервера:"
SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')
echo "   $SERVER_IP"
echo ""

# Проверяем DNS
echo "2. Проверка DNS записей:"
DNS_IP=$(dig +short $DOMAIN 2>/dev/null)

if [ -z "$DNS_IP" ]; then
    echo "   ❌ DNS записи не найдены для $DOMAIN"
    echo "   Настройте A-запись в панели управления доменом"
else
    echo "   Текущий IP в DNS: $DNS_IP"
    
    if [ "$DNS_IP" == "$SERVER_IP" ]; then
        echo "   ✅ DNS настроен правильно!"
    else
        echo "   ⚠️  DNS указывает на другой IP ($DNS_IP)"
        echo "   Ожидается: $SERVER_IP"
    fi
fi

echo ""

# Проверяем www поддомен
echo "3. Проверка www поддомена:"
WWW_DNS_IP=$(dig +short www.$DOMAIN 2>/dev/null)

if [ -z "$WWW_DNS_IP" ]; then
    echo "   ⚠️  DNS записи для www.$DOMAIN не найдены"
else
    echo "   Текущий IP в DNS: $WWW_DNS_IP"
    
    if [ "$WWW_DNS_IP" == "$SERVER_IP" ]; then
        echo "   ✅ www поддомен настроен правильно!"
    else
        echo "   ⚠️  www поддомен указывает на другой IP"
    fi
fi

echo ""

# Проверяем доступность через HTTP
echo "4. Проверка доступности через HTTP:"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://$DOMAIN 2>/dev/null)

if [ "$HTTP_CODE" == "200" ] || [ "$HTTP_CODE" == "301" ] || [ "$HTTP_CODE" == "302" ]; then
    echo "   ✅ Домен доступен через HTTP (код: $HTTP_CODE)"
else
    echo "   ⚠️  Домен недоступен через HTTP (код: $HTTP_CODE)"
fi

echo ""
echo "=== РЕКОМЕНДАЦИИ ==="
echo ""

if [ -z "$DNS_IP" ] || [ "$DNS_IP" != "$SERVER_IP" ]; then
    echo "1. Настройте A-записи в панели управления доменом:"
    echo "   Тип: A"
    echo "   Имя: @"
    echo "   Значение: $SERVER_IP"
    echo ""
    echo "   Тип: A"
    echo "   Имя: www"
    echo "   Значение: $SERVER_IP"
    echo ""
    echo "2. Подождите распространения DNS (5-30 минут)"
    echo "3. Запустите этот скрипт снова для проверки"
else
    echo "✅ DNS настроен правильно!"
    echo "Можно получать SSL сертификат:"
    echo "   sudo certbot --nginx -d $DOMAIN -d www.$DOMAIN"
fi


