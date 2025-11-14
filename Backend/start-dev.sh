#!/bin/bash
# Скрипт для запуска Backend и React в development режиме

echo "Запуск Backend и React приложения..."

# Проверяем, что мы в правильной папке
if [ ! -f "Backend.csproj" ]; then
    echo "Ошибка: Запустите скрипт из папки Backend"
    exit 1
fi

# Проверяем наличие ClientApp
if [ ! -f "ClientApp/package.json" ]; then
    echo "Ошибка: React приложение не найдено в ClientApp"
    echo "Скопируйте папки src/, public/ и файл package.json в Backend/ClientApp/"
    exit 1
fi

# Запускаем React dev server в фоне
echo "Запуск React dev server..."
cd ClientApp
npm start &
REACT_PID=$!
cd ..

# Ждем немного, чтобы React запустился
sleep 5

# Запускаем Backend
echo "Запуск Backend API..."
echo "Откройте: https://localhost:7227"
dotnet run

# Останавливаем React при остановке Backend
kill $REACT_PID

