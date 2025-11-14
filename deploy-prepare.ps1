# Полный скрипт подготовки проекта к деплою
# Этот скрипт выполняет все необходимые шаги для подготовки проекта к деплою на сервер

Write-Host "🚀 Подготовка проекта к деплою на сервер" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Проверка наличия необходимых инструментов
Write-Host "🔍 Проверка инструментов..." -ForegroundColor Cyan
$toolsOk = $true

# Проверка Node.js
try {
    $nodeVersion = node --version
    Write-Host "  ✓ Node.js: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Node.js не найден! Установите Node.js" -ForegroundColor Red
    $toolsOk = $false
}

# Проверка npm
try {
    $npmVersion = npm --version
    Write-Host "  ✓ npm: $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ npm не найден!" -ForegroundColor Red
    $toolsOk = $false
}

# Проверка .NET
try {
    $dotnetVersion = dotnet --version
    Write-Host "  ✓ .NET: $dotnetVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ .NET не найден! Установите .NET 8.0 SDK" -ForegroundColor Red
    $toolsOk = $false
}

if (-not $toolsOk) {
    Write-Host ""
    Write-Host "❌ Не все необходимые инструменты установлены!" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Шаг 1: Очистка проекта
Write-Host "🧹 Шаг 1: Очистка проекта..." -ForegroundColor Cyan
if (Test-Path "Backend\bin") {
    Remove-Item -Path "Backend\bin" -Recurse -Force -ErrorAction SilentlyContinue
}
if (Test-Path "Backend\obj") {
    Remove-Item -Path "Backend\obj" -Recurse -Force -ErrorAction SilentlyContinue
}
if (Test-Path "Backend\publish") {
    Remove-Item -Path "Backend\publish" -Recurse -Force -ErrorAction SilentlyContinue
}
if (Test-Path "Backend\wwwroot\build") {
    Remove-Item -Path "Backend\wwwroot\build" -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "  ✅ Очистка завершена" -ForegroundColor Green
Write-Host ""

# Шаг 2: Установка зависимостей React
Write-Host "📦 Шаг 2: Установка зависимостей React..." -ForegroundColor Cyan
$reactPath = "Backend\ClientApp"
if (-not (Test-Path $reactPath)) {
    Write-Host "  ❌ Ошибка: Папка $reactPath не найдена!" -ForegroundColor Red
    exit 1
}

Set-Location $reactPath

if (-not (Test-Path "node_modules")) {
    Write-Host "  📥 Установка npm пакетов..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  ❌ Ошибка установки зависимостей!" -ForegroundColor Red
        Set-Location "..\.."
        exit 1
    }
} else {
    Write-Host "  ✓ Зависимости уже установлены" -ForegroundColor Green
}

Set-Location "..\.."
Write-Host "  ✅ Зависимости готовы" -ForegroundColor Green
Write-Host ""

# Шаг 3: Сборка React приложения
Write-Host "🔨 Шаг 3: Сборка React приложения..." -ForegroundColor Cyan
Set-Location $reactPath
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "  ❌ Ошибка сборки React приложения!" -ForegroundColor Red
    Set-Location "..\.."
    exit 1
}

if (-not (Test-Path "build")) {
    Write-Host "  ❌ Ошибка: Папка build не создана!" -ForegroundColor Red
    Set-Location "..\.."
    exit 1
}

Set-Location "..\.."
Write-Host "  ✅ React приложение собрано" -ForegroundColor Green
Write-Host ""

# Шаг 4: Подготовка wwwroot
Write-Host "📁 Шаг 4: Подготовка wwwroot..." -ForegroundColor Cyan
$wwwrootPath = "Backend\wwwroot"
if (-not (Test-Path $wwwrootPath)) {
    New-Item -ItemType Directory -Path $wwwrootPath -Force | Out-Null
}

# Копирование build в wwwroot
$buildPath = "$wwwrootPath\build"
New-Item -ItemType Directory -Path $buildPath -Force | Out-Null
Copy-Item -Path "$reactPath\build\*" -Destination $buildPath -Recurse -Force

# Копирование JSON файлов
$publicPath = "$reactPath\public"
if (Test-Path $publicPath) {
    $jsonFiles = Get-ChildItem -Path $publicPath -Filter "*.json"
    foreach ($file in $jsonFiles) {
        Copy-Item -Path $file.FullName -Destination $wwwrootPath -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "  ✅ wwwroot подготовлен" -ForegroundColor Green
Write-Host ""

# Шаг 5: Публикация .NET приложения
Write-Host "🔨 Шаг 5: Публикация .NET приложения..." -ForegroundColor Cyan
Set-Location "Backend"
dotnet publish -c Release -o ./publish --no-self-contained
if ($LASTEXITCODE -ne 0) {
    Write-Host "  ❌ Ошибка публикации .NET приложения!" -ForegroundColor Red
    Set-Location ".."
    exit 1
}
Set-Location ".."

if (-not (Test-Path "Backend\publish")) {
    Write-Host "  ❌ Ошибка: Папка publish не создана!" -ForegroundColor Red
    exit 1
}

Write-Host "  ✅ .NET приложение опубликовано" -ForegroundColor Green
Write-Host ""

# Шаг 6: Создание архива для деплоя (опционально)
Write-Host "📦 Шаг 6: Создание архива для деплоя..." -ForegroundColor Cyan
$archivePath = "Backend\restaurant-deploy.zip"
if (Test-Path $archivePath) {
    Remove-Item -Path $archivePath -Force
}

Set-Location "Backend\publish"
Compress-Archive -Path * -DestinationPath "..\restaurant-deploy.zip" -Force
Set-Location "..\.."

if (Test-Path $archivePath) {
    $archiveSize = (Get-Item $archivePath).Length / 1MB
    Write-Host "  ✅ Архив создан: $archivePath ($([math]::Round($archiveSize, 2)) MB)" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Не удалось создать архив" -ForegroundColor Yellow
}
Write-Host ""

# Итоговая информация
Write-Host "✅ Проект готов к деплою!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Результаты:" -ForegroundColor Cyan
Write-Host "  • React build: Backend\ClientApp\build" -ForegroundColor White
Write-Host "  • wwwroot build: Backend\wwwroot\build" -ForegroundColor White
Write-Host "  • .NET publish: Backend\publish" -ForegroundColor White
if (Test-Path $archivePath) {
    Write-Host "  • Архив: $archivePath" -ForegroundColor White
}
Write-Host ""
Write-Host "📝 Следующие шаги для деплоя:" -ForegroundColor Cyan
Write-Host "  1. Скопируйте содержимое Backend\publish на сервер" -ForegroundColor White
Write-Host "  2. Или используйте архив: Backend\restaurant-deploy.zip" -ForegroundColor White
Write-Host "  3. На сервере установите .NET 8.0 Runtime" -ForegroundColor White
Write-Host "  4. Настройте переменную окружения: ASPNETCORE_ENVIRONMENT=Production" -ForegroundColor White
Write-Host "  5. Настройте systemd service (см. Backend\restaurant.service)" -ForegroundColor White
Write-Host "  6. Настройте Nginx для проксирования (см. DEPLOY_UBUNTU.md)" -ForegroundColor White
Write-Host ""

