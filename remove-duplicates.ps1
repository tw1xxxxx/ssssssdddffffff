# Скрипт для удаления дубликатов React проекта из корня
# ВАЖНО: Этот скрипт удалит src/, public/ и package.json из корня проекта
# Оставит только Backend/ClientApp/ как единственный источник

Write-Host "Удаление дубликатов React проекта из корня..." -ForegroundColor Yellow
Write-Host ""

# Проверяем, что Backend/ClientApp существует
if (-not (Test-Path "Backend\ClientApp\src")) {
    Write-Host "ОШИБКА: Backend\ClientApp\src не найден!" -ForegroundColor Red
    Write-Host "Сначала скопируйте файлы: .\copy-react-to-backend.ps1" -ForegroundColor Yellow
    exit 1
}

Write-Host "Проверка наличия Backend/ClientApp..." -ForegroundColor Cyan
Write-Host "  ✓ Backend\ClientApp\src существует" -ForegroundColor Green
Write-Host "  ✓ Backend\ClientApp\public существует" -ForegroundColor Green
Write-Host "  ✓ Backend\ClientApp\package.json существует" -ForegroundColor Green
Write-Host ""

# Удаляем дубликаты из корня
Write-Host "Удаление дубликатов из корня проекта..." -ForegroundColor Cyan

if (Test-Path "src") {
    Remove-Item "src" -Recurse -Force
    Write-Host "  ✓ src удалена из корня" -ForegroundColor Green
} else {
    Write-Host "  - src не найдена в корне" -ForegroundColor Gray
}

if (Test-Path "public") {
    Remove-Item "public" -Recurse -Force
    Write-Host "  ✓ public удалена из корня" -ForegroundColor Green
} else {
    Write-Host "  - public не найдена в корне" -ForegroundColor Gray
}

if (Test-Path "package.json") {
    Remove-Item "package.json" -Force
    Write-Host "  ✓ package.json удален из корня" -ForegroundColor Green
} else {
    Write-Host "  - package.json не найден в корне" -ForegroundColor Gray
}

if (Test-Path "package-lock.json") {
    Remove-Item "package-lock.json" -Force
    Write-Host "  ✓ package-lock.json удален из корня" -ForegroundColor Green
}

if (Test-Path "node_modules") {
    Write-Host "  ⚠ node_modules найден в корне (не удаляется автоматически)" -ForegroundColor Yellow
    Write-Host "    Удалите вручную, если не нужен: Remove-Item node_modules -Recurse -Force" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Готово! Теперь единственный источник React проекта:" -ForegroundColor Green
Write-Host "  Backend\ClientApp\" -ForegroundColor Cyan
Write-Host ""
Write-Host "Для работы с React:" -ForegroundColor Yellow
Write-Host "  cd Backend\ClientApp" -ForegroundColor Cyan
Write-Host "  npm install  # если нужно" -ForegroundColor Cyan
Write-Host "  npm start    # для разработки" -ForegroundColor Cyan
Write-Host ""
Write-Host "Для запуска бэкенда (который автоматически запустит React):" -ForegroundColor Yellow
Write-Host "  cd Backend" -ForegroundColor Cyan
Write-Host "  dotnet run" -ForegroundColor Cyan

