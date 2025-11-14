# НАСТРОЙКА DNS ДЛЯ ПОЛУЧЕНИЯ SSL СЕРТИФИКАТА
============================================

## Проблема

Certbot не может получить сертификат, потому что домен `traktir-tbilisi.ru` не указывает на ваш сервер.

Ошибка: `no valid A records found for traktir-tbilisi.ru`

## Решение

### Шаг 1: Узнайте IP-адрес вашего сервера

```bash
# Вариант 1: Через curl
curl ifconfig.me

# Вариант 2: Через hostname
hostname -I

# Вариант 3: Через ip
ip addr show | grep "inet " | grep -v 127.0.0.1
```

### Шаг 2: Проверьте текущие DNS записи

```bash
# Проверьте A-запись
nslookup traktir-tbilisi.ru

# Или через dig
dig traktir-tbilisi.ru A

# Проверьте, что домен указывает на ваш IP
dig +short traktir-tbilisi.ru
```

### Шаг 3: Настройте DNS записи

В панели управления вашего домена (где вы регистрировали `traktir-tbilisi.ru`) добавьте A-записи:

```
Тип: A
Имя: @
Значение: IP_вашего_сервера
TTL: 3600 (или автоматически)

Тип: A
Имя: www
Значение: IP_вашего_сервера
TTL: 3600 (или автоматически)
```

### Шаг 4: Дождитесь распространения DNS

После настройки DNS нужно подождать:
- Обычно: 5-30 минут
- Максимум: до 48 часов

Проверяйте распространение:
```bash
# Проверяйте каждые 5 минут
watch -n 300 'dig +short traktir-tbilisi.ru'
```

### Шаг 5: После распространения DNS получите сертификат

```bash
# Запустите nginx (если остановлен)
sudo systemctl start nginx

# Получите сертификат
sudo certbot --nginx -d traktir-tbilisi.ru -d www.traktir-tbilisi.ru
```

## Альтернативный способ: DNS-валидация (без nginx)

Если nginx не запущен или DNS еще не распространился, можно использовать DNS-валидацию:

```bash
sudo certbot certonly --manual --preferred-challenges dns -d traktir-tbilisi.ru -d www.traktir-tbilisi.ru
```

Certbot даст вам TXT-запись, которую нужно добавить в DNS.

## Быстрая проверка DNS

```bash
#!/bin/bash
DOMAIN="traktir-tbilisi.ru"
IP=$(curl -s ifconfig.me)

echo "IP вашего сервера: $IP"
echo ""
echo "Проверка DNS для $DOMAIN:"
DNS_IP=$(dig +short $DOMAIN)

if [ "$DNS_IP" == "$IP" ]; then
    echo "✅ DNS настроен правильно: $DNS_IP"
else
    echo "❌ DNS не настроен. Текущий IP: $DNS_IP, ожидается: $IP"
fi
```


