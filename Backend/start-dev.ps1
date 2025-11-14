# Скрипт для запуска Backend и React в development режиме

Write-Host "Запуск Backend и React приложения..." -ForegroundColor Green

# Проверяем, что мы в правильной папке
if (-not (Test-Path "Backend.csproj")) {
    Write-Host "Ошибка: Запустите скрипт из папки Backend" -ForegroundColor Red
    exit 1
}

# Проверяем наличие ClientApp
if (-not (Test-Path "ClientApp\package.json")) {
    Write-Host "Ошибка: React приложение не найдено в ClientApp" -ForegroundColor Red
    Write-Host "Скопируйте папки src/, public/ и файл package.json в Backend/ClientApp/" -ForegroundColor Yellow
    exit 1
}

# Запускаем React dev server в фоне
Write-Host "Запуск React dev server..." -ForegroundColor Cyan
$reactJob = Start-Job -ScriptBlock {
    Set-Location $using:PWD
    Set-Location ClientApp
    npm start
}

# Ждем немного, чтобы React запустился
Start-Sleep -Seconds 5

# Запускаем Backend
Write-Host "Запуск Backend API..." -ForegroundColor Cyan
Write-Host "Откройте: https://localhost:7227" -ForegroundColor Green
dotnet run

# Останавливаем React при остановке Backend
Stop-Job $reactJob
Remove-Job $reactJob

