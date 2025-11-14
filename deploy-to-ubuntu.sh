#!/bin/bash

# Скрипт для автоматического деплоя на Ubuntu сервер
# Использование: ./deploy-to-ubuntu.sh user@server-ip /var/www/restaurant

set -e  # Остановка при ошибке

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Проверка аргументов
if [ $# -lt 2 ]; then
    echo -e "${RED}Использование: $0 user@server-ip /path/to/deploy${NC}"
    echo "Пример: $0 user@192.168.1.100 /var/www/restaurant"
    exit 1
fi

SERVER=$1
DEPLOY_PATH=$2
LOCAL_PUBLISH_PATH="Backend/publish"

echo -e "${GREEN}🚀 Начало деплоя на Ubuntu сервер${NC}"
echo -e "Сервер: ${YELLOW}$SERVER${NC}"
echo -e "Путь: ${YELLOW}$DEPLOY_PATH${NC}"

# Проверка наличия publish папки
if [ ! -d "$LOCAL_PUBLISH_PATH" ]; then
    echo -e "${RED}❌ Ошибка: Папка $LOCAL_PUBLISH_PATH не найдена${NC}"
    echo "Сначала выполните: .\prepare-deploy.ps1"
    exit 1
fi

# Создание временного архива
echo -e "${YELLOW}📦 Создание архива...${NC}"
ARCHIVE_NAME="restaurant-deploy-$(date +%Y%m%d_%H%M%S).tar.gz"
cd Backend
tar -czf "../$ARCHIVE_NAME" -C publish .
cd ..

# Копирование на сервер
echo -e "${YELLOW}📤 Копирование на сервер...${NC}"
scp "$ARCHIVE_NAME" "$SERVER:/tmp/"

# Выполнение команд на сервере
echo -e "${YELLOW}🔧 Настройка на сервере...${NC}"
ssh "$SERVER" << EOF
set -e

# Создание папки если не существует
sudo mkdir -p $DEPLOY_PATH/Backend
sudo chown -R \$USER:\$USER $DEPLOY_PATH

# Остановка service (если запущен)
if systemctl is-active --quiet restaurant.service 2>/dev/null; then
    echo "Остановка service..."
    sudo systemctl stop restaurant.service
fi

# Создание бэкапа
if [ -d "$DEPLOY_PATH/Backend/publish" ]; then
    echo "Создание бэкапа..."
    BACKUP_NAME="publish.backup.\$(date +%Y%m%d_%H%M%S)"
    sudo cp -r $DEPLOY_PATH/Backend/publish $DEPLOY_PATH/Backend/\$BACKUP_NAME
    echo "Бэкап создан: \$BACKUP_NAME"
fi

# Распаковка новой версии
echo "Распаковка новой версии..."
cd $DEPLOY_PATH/Backend
sudo rm -rf publish
sudo mkdir -p publish
sudo tar -xzf /tmp/$ARCHIVE_NAME -C publish/
sudo rm /tmp/$ARCHIVE_NAME

# Установка прав доступа
echo "Установка прав доступа..."
sudo chown -R www-data:www-data $DEPLOY_PATH
sudo chmod -R 755 $DEPLOY_PATH
sudo chmod -R 775 $DEPLOY_PATH/Backend/publish/wwwroot

# Запуск service
if systemctl is-enabled --quiet restaurant.service 2>/dev/null; then
    echo "Запуск service..."
    sudo systemctl start restaurant.service
    sleep 2
    sudo systemctl status restaurant.service --no-pager
else
    echo -e "${YELLOW}⚠️  Service не настроен. Настройте его вручную.${NC}"
fi

echo -e "${GREEN}✅ Деплой завершен!${NC}"
EOF

# Удаление локального архива
rm "$ARCHIVE_NAME"

echo -e "${GREEN}✅ Деплой успешно завершен!${NC}"
echo -e "${YELLOW}Проверьте статус на сервере:${NC}"
echo "  ssh $SERVER 'sudo systemctl status restaurant.service'"

