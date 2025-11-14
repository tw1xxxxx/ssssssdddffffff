# Скрипт для очистки проекта перед деплоем
Write-Host "🧹 Очистка проекта для деплоя..." -ForegroundColor Cyan

# Очистка .NET build файлов
Write-Host "`n📦 Очистка .NET build файлов..." -ForegroundColor Yellow
if (Test-Path "Backend\bin") {
    Remove-Item -Path "Backend\bin" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\bin" -ForegroundColor Green
}
if (Test-Path "Backend\obj") {
    Remove-Item -Path "Backend\obj" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\obj" -ForegroundColor Green
}

# Очистка React build файлов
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

# Очистка node_modules (опционально, можно закомментировать если нужно)
Write-Host "`n📦 Очистка node_modules..." -ForegroundColor Yellow
if (Test-Path "Backend\ClientApp\node_modules") {
    Remove-Item -Path "Backend\ClientApp\node_modules" -Recurse -Force
    Write-Host "✅ Удалена папка Backend\ClientApp\node_modules" -ForegroundColor Green
}
if (Test-Path "node_modules") {
    Remove-Item -Path "node_modules" -Recurse -Force
    Write-Host "✅ Удалена папка node_modules" -ForegroundColor Green
}

# Очистка временных файлов
Write-Host "`n📦 Очистка временных файлов..." -ForegroundColor Yellow
Get-ChildItem -Path . -Recurse -Include "*.log", "*.tmp", ".DS_Store", "Thumbs.db" -ErrorAction SilentlyContinue | Remove-Item -Force
Write-Host "✅ Удалены временные файлы" -ForegroundColor Green

Write-Host "`n✅ Очистка завершена!" -ForegroundColor Green
Write-Host "`n📝 Следующие шаги:" -ForegroundColor Cyan
Write-Host "   1. Запустите: cd Backend\ClientApp && npm install" -ForegroundColor White
Write-Host "   2. Запустите: cd Backend\ClientApp && npm run build" -ForegroundColor White
Write-Host "   3. Запустите: .\prepare-deploy.ps1" -ForegroundColor White

