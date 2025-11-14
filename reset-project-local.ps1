# Скрипт для полной очистки локальных настроек проекта
# Использование: .\reset-project-local.ps1

Write-Host "🧹 Полная очистка локальных настроек проекта..." -ForegroundColor Cyan
Write-Host "⚠️  ВНИМАНИЕ: Это удалит все локальные build файлы, кеши и настройки!" -ForegroundColor Yellow
Write-Host ""

$confirm = Read-Host "Продолжить? (y/N)"
if ($confirm -ne "y" -and $confirm -ne "Y") {
    Write-Host "Отменено." -ForegroundColor Yellow
    exit
}

# 1. Очистка .NET build файлов
Write-Host "`n📦 Очистка .NET build файлов..." -ForegroundColor Yellow
if (Test-Path "Backend\bin") {
    Remove-Item -Path "Backend\bin" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\bin" -ForegroundColor Green
}
if (Test-Path "Backend\obj") {
    Remove-Item -Path "Backend\obj" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\obj" -ForegroundColor Green
}

# 2. Очистка React build файлов
Write-Host "`n📦 Очистка React build файлов..." -ForegroundColor Yellow
if (Test-Path "Backend\ClientApp\build") {
    Remove-Item -Path "Backend\ClientApp\build" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\ClientApp\build" -ForegroundColor Green
}
if (Test-Path "Backend\wwwroot\build") {
    Remove-Item -Path "Backend\wwwroot\build" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\wwwroot\build" -ForegroundColor Green
}
if (Test-Path "build") {
    Remove-Item -Path "build" -Recurse -Force
    Write-Host "✅ Удалена папка build" -ForegroundColor Green
}

# 3. Очистка node_modules
Write-Host "`n📦 Очистка node_modules..." -ForegroundColor Yellow
if (Test-Path "Backend\ClientApp\node_modules") {
    Remove-Item -Path "Backend\ClientApp\node_modules" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\ClientApp\node_modules" -ForegroundColor Green
}
if (Test-Path "node_modules") {
    Remove-Item -Path "node_modules" -Recurse -Force
    Write-Host "✅ Удалена папка node_modules" -ForegroundColor Green
}

# 4. Очистка publish папок
Write-Host "`n📦 Очистка publish папок..." -ForegroundColor Yellow
if (Test-Path "Backend\publish") {
    Remove-Item -Path "Backend\publish" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\publish" -ForegroundColor Green
}

# 5. Очистка временных файлов
Write-Host "`n📦 Очистка временных файлов..." -ForegroundColor Yellow
Get-ChildItem -Path . -Recurse -Include "*.log", "*.tmp", ".DS_Store", "Thumbs.db", "*.cache" -ErrorAction SilentlyContinue | Remove-Item -Force
Write-Host "✅ Удалены временные файлы" -ForegroundColor Green

# 6. Очистка кешей
Write-Host "`n📦 Очистка кешей..." -ForegroundColor Yellow

# Очистка npm кеша (опционально)
$clearNpmCache = Read-Host "Очистить npm кеш? (y/N)"
if ($clearNpmCache -eq "y" -or $clearNpmCache -eq "Y") {
    npm cache clean --force
    Write-Host "✅ npm кеш очищен" -ForegroundColor Green
}

# Очистка .NET кеша (опционально)
$clearDotnetCache = Read-Host "Очистить .NET кеш? (y/N)"
if ($clearDotnetCache -eq "y" -or $clearDotnetCache -eq "Y") {
    dotnet nuget locals all --clear
    Write-Host "✅ .NET кеш очищен" -ForegroundColor Green
}

# 7. Очистка архивов деплоя
Write-Host "`n📦 Очистка архивов деплоя..." -ForegroundColor Yellow
Get-ChildItem -Path . -Include "*.zip", "*.tar.gz", "restaurant-deploy.*" -ErrorAction SilentlyContinue | Remove-Item -Force
Write-Host "✅ Удалены архивы деплоя" -ForegroundColor Green

Write-Host "`n✅ Очистка завершена!" -ForegroundColor Green
Write-Host "`n📝 Следующие шаги:" -ForegroundColor Cyan
Write-Host "   1. Обновите git репозиторий: git pull origin main" -ForegroundColor White
Write-Host "   2. Установите зависимости: cd Backend\ClientApp && npm install" -ForegroundColor White
Write-Host "   3. Соберите проект: npm run build" -ForegroundColor White

