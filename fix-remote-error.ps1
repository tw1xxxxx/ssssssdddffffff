# Скрипт для исправления ошибки "remote origin already exists"
Write-Host "🔧 Исправление Git remote..." -ForegroundColor Cyan

# Показываем текущий remote
Write-Host "`n📋 Текущий remote:" -ForegroundColor Yellow
git remote -v

Write-Host "`n❓ Выберите действие:" -ForegroundColor Yellow
Write-Host "1. Изменить URL существующего remote (origin)" -ForegroundColor White
Write-Host "2. Удалить старый remote и добавить новый" -ForegroundColor White

$choice = Read-Host "`nВыберите вариант (1 или 2)"

if ($choice -eq "1") {
    Write-Host "`nВведите новый URL репозитория:" -ForegroundColor Yellow
    Write-Host "Пример: https://github.com/username/repository.git" -ForegroundColor Gray
    $newUrl = Read-Host "URL"
    
    if ($newUrl) {
        git remote set-url origin $newUrl
        Write-Host "`n✅ URL изменен!" -ForegroundColor Green
        Write-Host "`nНовый remote:" -ForegroundColor Yellow
        git remote -v
    } else {
        Write-Host "❌ URL не введен" -ForegroundColor Red
    }
}
elseif ($choice -eq "2") {
    Write-Host "`nВведите новый URL репозитория:" -ForegroundColor Yellow
    Write-Host "Пример: https://github.com/username/repository.git" -ForegroundColor Gray
    $newUrl = Read-Host "URL"
    
    if ($newUrl) {
        git remote remove origin
        git remote add origin $newUrl
        Write-Host "`n✅ Remote пересоздан!" -ForegroundColor Green
        Write-Host "`nНовый remote:" -ForegroundColor Yellow
        git remote -v
    } else {
        Write-Host "❌ URL не введен" -ForegroundColor Red
    }
}
else {
    Write-Host "❌ Неверный выбор" -ForegroundColor Red
}

Write-Host "`n💡 Перезапустите VS Code после изменения" -ForegroundColor Cyan

