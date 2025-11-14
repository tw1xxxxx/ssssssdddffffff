# Скрипт для копирования React файлов в Backend/ClientApp

Write-Host "Копирование React файлов в Backend/ClientApp..." -ForegroundColor Green

# Проверяем, что мы в корне проекта
if (-not (Test-Path "package.json")) {
    Write-Host "Ошибка: Запустите скрипт из корня проекта" -ForegroundColor Red
    exit 1
}

# Создаем папку ClientApp
$clientAppPath = "Backend\ClientApp"
if (-not (Test-Path $clientAppPath)) {
    New-Item -ItemType Directory -Path $clientAppPath -Force | Out-Null
    Write-Host "Создана папка: $clientAppPath" -ForegroundColor Cyan
}

# Копируем файлы
Write-Host "Копирование src/..." -ForegroundColor Cyan
if (Test-Path "src") {
    Copy-Item "src" -Destination "$clientAppPath\src" -Recurse -Force
    Write-Host "  ✓ src скопирована" -ForegroundColor Green
} else {
    Write-Host "  ✗ Папка src не найдена" -ForegroundColor Red
}

Write-Host "Копирование public/..." -ForegroundColor Cyan
if (Test-Path "public") {
    Copy-Item "public" -Destination "$clientAppPath\public" -Recurse -Force
    Write-Host "  ✓ public скопирована" -ForegroundColor Green
} else {
    Write-Host "  ✗ Папка public не найдена" -ForegroundColor Red
}

Write-Host "Копирование package.json..." -ForegroundColor Cyan
if (Test-Path "package.json") {
    Copy-Item "package.json" -Destination "$clientAppPath\package.json" -Force
    Write-Host "  ✓ package.json скопирован" -ForegroundColor Green
} else {
    Write-Host "  ✗ package.json не найден" -ForegroundColor Red
}

if (Test-Path "package-lock.json") {
    Copy-Item "package-lock.json" -Destination "$clientAppPath\package-lock.json" -Force
    Write-Host "  ✓ package-lock.json скопирован" -ForegroundColor Green
}

Write-Host "`nГотово! Теперь выполните:" -ForegroundColor Green
Write-Host "  cd Backend\ClientApp" -ForegroundColor Yellow
Write-Host "  npm install" -ForegroundColor Yellow
Write-Host "  cd .." -ForegroundColor Yellow
Write-Host "  dotnet run" -ForegroundColor Yellow

