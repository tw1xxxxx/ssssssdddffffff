# Скрипт для автоматической сборки проекта для деплоя

Write-Host "🚀 Начало сборки проекта для деплоя..." -ForegroundColor Green
Write-Host ""

# Шаг 1: Сборка React приложения
Write-Host "📦 Шаг 1: Сборка React приложения..." -ForegroundColor Cyan
$reactPath = "Backend\ClientApp"
if (-not (Test-Path $reactPath)) {
    Write-Host "❌ Ошибка: Папка $reactPath не найдена!" -ForegroundColor Red
    exit 1
}

Set-Location $reactPath

# Проверяем, установлены ли зависимости
if (-not (Test-Path "node_modules")) {
    Write-Host "📥 Установка зависимостей..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Ошибка установки зависимостей!" -ForegroundColor Red
        exit 1
    }
}

# Собираем React приложение
Write-Host "🔨 Сборка React приложения..." -ForegroundColor Yellow
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Ошибка сборки React приложения!" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path "build")) {
    Write-Host "❌ Ошибка: Папка build не создана!" -ForegroundColor Red
    exit 1
}

Write-Host "✅ React приложение собрано" -ForegroundColor Green
Set-Location "..\.."

# Шаг 2: Создание папки wwwroot/build
Write-Host ""
Write-Host "📁 Шаг 2: Подготовка папки wwwroot/build..." -ForegroundColor Cyan
$wwwrootPath = "Backend\wwwroot"
$buildPath = "$wwwrootPath\build"

if (-not (Test-Path $wwwrootPath)) {
    New-Item -ItemType Directory -Path $wwwrootPath -Force | Out-Null
    Write-Host "✅ Создана папка $wwwrootPath" -ForegroundColor Green
}

if (Test-Path $buildPath) {
    Write-Host "🗑️  Очистка старой папки build..." -ForegroundColor Yellow
    Remove-Item -Path $buildPath -Recurse -Force
}

New-Item -ItemType Directory -Path $buildPath -Force | Out-Null
Write-Host "✅ Папка $buildPath создана" -ForegroundColor Green

# Шаг 3: Копирование build в wwwroot
Write-Host ""
Write-Host "📋 Шаг 3: Копирование build в wwwroot..." -ForegroundColor Cyan
$sourceBuild = "Backend\ClientApp\build"
Copy-Item -Path "$sourceBuild\*" -Destination $buildPath -Recurse -Force
Write-Host "✅ Файлы скопированы в $buildPath" -ForegroundColor Green

# Шаг 4: Копирование JSON файлов из public в wwwroot (для доступа через статические файлы)
Write-Host ""
Write-Host "📄 Шаг 4: Копирование JSON файлов..." -ForegroundColor Cyan
$publicPath = "Backend\ClientApp\public"
if (Test-Path $publicPath) {
    $jsonFiles = Get-ChildItem -Path $publicPath -Filter "*.json"
    foreach ($file in $jsonFiles) {
        Copy-Item -Path $file.FullName -Destination $wwwrootPath -Force
        Write-Host "  ✓ Скопирован $($file.Name)" -ForegroundColor Gray
    }
    Write-Host "✅ JSON файлы скопированы" -ForegroundColor Green
} else {
    Write-Host "⚠️  Папка $publicPath не найдена" -ForegroundColor Yellow
}

# Шаг 5: Публикация .NET приложения
Write-Host ""
Write-Host "🔨 Шаг 5: Публикация .NET приложения..." -ForegroundColor Cyan
Set-Location "Backend"

$publishPath = "publish"
if (Test-Path $publishPath) {
    Write-Host "🗑️  Очистка старой папки publish..." -ForegroundColor Yellow
    Remove-Item -Path $publishPath -Recurse -Force
}

dotnet publish -c Release -o $publishPath
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Ошибка публикации .NET приложения!" -ForegroundColor Red
    Set-Location ".."
    exit 1
}

Set-Location ".."

Write-Host ""
Write-Host "✅ Сборка завершена успешно!" -ForegroundColor Green
Write-Host ""
Write-Host "📦 Файлы для деплоя:" -ForegroundColor Cyan
Write-Host "  - Backend\publish\ - все файлы для загрузки на хостинг" -ForegroundColor White
Write-Host ""
Write-Host "📋 Следующие шаги:" -ForegroundColor Cyan
Write-Host "  1. Загрузите содержимое папки Backend\publish\ на ваш хостинг" -ForegroundColor White
Write-Host "  2. Убедитесь, что на хостинге установлен .NET 8.0 Runtime" -ForegroundColor White
Write-Host "  3. Настройте переменные окружения:" -ForegroundColor White
Write-Host "     - ASPNETCORE_ENVIRONMENT=Production" -ForegroundColor Gray
Write-Host "  4. Запустите приложение: dotnet Backend.dll" -ForegroundColor White
Write-Host ""
Write-Host "📖 Подробная инструкция в файле DEPLOY_GUIDE.md" -ForegroundColor Yellow

