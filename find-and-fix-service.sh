#!/bin/bash

# Скрипт для поиска Backend.dll и исправления service

echo "🔍 Поиск Backend.dll на сервере..."
echo ""

# Ищем все Backend.dll файлы
echo "Ищем Backend.dll в /home:"
find /home -name "Backend.dll" 2>/dev/null

echo ""
echo "=========================================="

# Ищем папки Backend
echo "Ищем папки Backend:"
find /home -type d -name "Backend" 2>/dev/null | head -5

echo ""
echo "=========================================="

# Проверяем структуру найденных папок
BACKEND_DIRS=$(find /home -type d -name "Backend" 2>/dev/null)

for dir in $BACKEND_DIRS; do
    echo ""
    echo "📁 Проверяем: $dir"
    echo "-------------------"
    
    # Проверяем publish
    if [ -d "$dir/publish" ]; then
        echo "  ✅ publish/ существует"
        if [ -f "$dir/publish/Backend.dll" ]; then
            echo "  ✅ Backend.dll найден в publish/"
            echo ""
            echo "  📝 Правильные пути для service:"
            echo "  WorkingDirectory=$dir/publish"
            echo "  ExecStart=/usr/bin/dotnet $dir/publish/Backend.dll"
        else
            echo "  ❌ Backend.dll НЕ найден в publish/"
        fi
    else
        echo "  ❌ publish/ не существует"
    fi
    
    # Проверяем bin/Release
    if [ -d "$dir/bin/Release" ]; then
        echo "  ✅ bin/Release/ существует"
        RELEASE_DLL=$(find "$dir/bin/Release" -name "Backend.dll" 2>/dev/null | head -1)
        if [ -n "$RELEASE_DLL" ]; then
            echo "  ✅ Backend.dll найден: $RELEASE_DLL"
        fi
    fi
done

echo ""
echo "=========================================="
echo "💡 Рекомендации:"
echo ""

# Проверяем нужно ли собрать publish
for dir in $BACKEND_DIRS; do
    if [ ! -d "$dir/publish" ] || [ ! -f "$dir/publish/Backend.dll" ]; then
        echo "📦 Нужно собрать production версию:"
        echo "   cd $dir"
        echo "   dotnet publish -c Release -o ./publish"
        echo ""
    fi
done

