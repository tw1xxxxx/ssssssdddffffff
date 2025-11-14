#!/bin/bash

# Скрипт для полной очистки локальных настроек проекта (для Linux/Mac)
# Использование: ./reset-project-local.sh

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}🧹 Полная очистка локальных настроек проекта...${NC}"
echo -e "${YELLOW}⚠️  ВНИМАНИЕ: Это удалит все локальные build файлы, кеши и настройки!${NC}"
echo ""

read -p "Продолжить? (y/N): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo -e "${YELLOW}Отменено.${NC}"
    exit 0
fi

# 1. Очистка .NET build файлов
echo -e "\n${YELLOW}📦 Очистка .NET build файлов...${NC}"
if [ -d "Backend/bin" ]; then
    rm -rf Backend/bin
    echo -e "${GREEN}✅ Удалена папка Backend/bin${NC}"
fi
if [ -d "Backend/obj" ]; then
    rm -rf Backend/obj
    echo -e "${GREEN}✅ Удалена папка Backend/obj${NC}"
fi

# 2. Очистка React build файлов
echo -e "\n${YELLOW}📦 Очистка React build файлов...${NC}"
if [ -d "Backend/ClientApp/build" ]; then
    rm -rf Backend/ClientApp/build
    echo -e "${GREEN}✅ Удалена папка Backend/ClientApp/build${NC}"
fi
if [ -d "Backend/wwwroot/build" ]; then
    rm -rf Backend/wwwroot/build
    echo -e "${GREEN}✅ Удалена папка Backend/wwwroot/build${NC}"
fi
if [ -d "build" ]; then
    rm -rf build
    echo -e "${GREEN}✅ Удалена папка build${NC}"
fi

# 3. Очистка node_modules
echo -e "\n${YELLOW}📦 Очистка node_modules...${NC}"
if [ -d "Backend/ClientApp/node_modules" ]; then
    rm -rf Backend/ClientApp/node_modules
    echo -e "${GREEN}✅ Удалена папка Backend/ClientApp/node_modules${NC}"
fi
if [ -d "node_modules" ]; then
    rm -rf node_modules
    echo -e "${GREEN}✅ Удалена папка node_modules${NC}"
fi

# 4. Очистка publish папок
echo -e "\n${YELLOW}📦 Очистка publish папок...${NC}"
if [ -d "Backend/publish" ]; then
    rm -rf Backend/publish
    echo -e "${GREEN}✅ Удалена папка Backend/publish${NC}"
fi

# 5. Очистка временных файлов
echo -e "\n${YELLOW}📦 Очистка временных файлов...${NC}"
find . -type f \( -name "*.log" -o -name "*.tmp" -o -name ".DS_Store" -o -name "Thumbs.db" -o -name "*.cache" \) -delete 2>/dev/null || true
echo -e "${GREEN}✅ Удалены временные файлы${NC}"

# 6. Очистка архивов деплоя
echo -e "\n${YELLOW}📦 Очистка архивов деплоя...${NC}"
find . -type f \( -name "*.zip" -o -name "*.tar.gz" -o -name "restaurant-deploy.*" \) -delete 2>/dev/null || true
echo -e "${GREEN}✅ Удалены архивы деплоя${NC}"

# 7. Очистка кешей (опционально)
echo -e "\n${YELLOW}📦 Очистка кешей...${NC}"
read -p "Очистить npm кеш? (y/N): " clearNpmCache
if [ "$clearNpmCache" = "y" ] || [ "$clearNpmCache" = "Y" ]; then
    npm cache clean --force
    echo -e "${GREEN}✅ npm кеш очищен${NC}"
fi

read -p "Очистить .NET кеш? (y/N): " clearDotnetCache
if [ "$clearDotnetCache" = "y" ] || [ "$clearDotnetCache" = "Y" ]; then
    dotnet nuget locals all --clear
    echo -e "${GREEN}✅ .NET кеш очищен${NC}"
fi

echo -e "\n${GREEN}✅ Очистка завершена!${NC}"
echo -e "\n${YELLOW}📝 Следующие шаги:${NC}"
echo "   1. Обновите git репозиторий: git pull origin main"
echo "   2. Установите зависимости: cd Backend/ClientApp && npm install"
echo "   3. Соберите проект: npm run build"

