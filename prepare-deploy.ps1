# Скрипт для подготовки проекта к деплою
Write-Host "🚀 Подготовка проекта к деплою..." -ForegroundColor Cyan

# Проверяем наличие build
if (-not (Test-Path "Backend\ClientApp\build")) {
    Write-Host "`n❌ Ошибка: React build не найден!" -ForegroundColor Red
    Write-Host "   Сначала выполните: cd Backend\ClientApp && npm run build" -ForegroundColor Yellow
    exit 1
}

# Копируем build в wwwroot
Write-Host "`n📦 Копирование React build в wwwroot..." -ForegroundColor Yellow
if (Test-Path "Backend\wwwroot\build") {
    Remove-Item -Path "Backend\wwwroot\build" -Recurse -Force
}
Copy-Item -Path "Backend\ClientApp\build\*" -Destination "Backend\wwwroot\build\" -Recurse -Force
Write-Host "✅ Build скопирован в Backend\wwwroot\build" -ForegroundColor Green

# Копируем JSON файлы из public в wwwroot/build если их там нет
Write-Host "`n📦 Проверка JSON файлов..." -ForegroundColor Yellow
$jsonFiles = @("menu.json", "categories.json", "reservations.json", "theme.json", "photos.json")
foreach ($file in $jsonFiles) {
    $sourcePath = "Backend\ClientApp\public\$file"
    $destPath = "Backend\wwwroot\build\$file"
    
    if (Test-Path $sourcePath) {
        if (-not (Test-Path $destPath)) {
            Copy-Item -Path $sourcePath -Destination $destPath -Force
            Write-Host "✅ Скопирован $file" -ForegroundColor Green
        } else {
            Write-Host "⚠️  $file уже существует в build, пропускаем" -ForegroundColor Yellow
        }
    }
}

# Создаем production publish
Write-Host "`n📦 Создание production build..." -ForegroundColor Yellow
Set-Location Backend
dotnet publish -c Release -o ./publish --no-self-contained
Set-Location ..

if (Test-Path "Backend\publish") {
    Write-Host "✅ Production build создан в Backend\publish" -ForegroundColor Green
} else {
    Write-Host "❌ Ошибка при создании production build" -ForegroundColor Red
    exit 1
}

Write-Host "`n✅ Проект готов к деплою!" -ForegroundColor Green
Write-Host "`n📝 Следующие шаги:" -ForegroundColor Cyan
Write-Host "   1. Скопируйте содержимое Backend\publish на сервер" -ForegroundColor White
Write-Host "   2. Убедитесь, что ASPNETCORE_ENVIRONMENT=Production на сервере" -ForegroundColor White
Write-Host "   3. Настройте веб-сервер (IIS/Nginx) для проксирования /api/*" -ForegroundColor White
Write-Host "   4. Убедитесь, что CORS настроен для вашего домена" -ForegroundColor White

