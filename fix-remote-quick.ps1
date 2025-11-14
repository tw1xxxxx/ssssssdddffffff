# Быстрое исправление ошибки "remote origin already exists"
Write-Host "🔧 Исправление Git remote..." -ForegroundColor Cyan

# Показываем текущий remote
Write-Host "`n📋 Текущий remote:" -ForegroundColor Yellow
git remote -v

Write-Host "`nВведите правильный URL репозитория:" -ForegroundColor Yellow
Write-Host "Пример: https://github.com/username/repository.git" -ForegroundColor Gray
$newUrl = Read-Host "URL"

if ($newUrl) {
    # Удаляем старый remote
    git remote remove origin
    
    # Добавляем новый
    git remote add origin $newUrl
    
    Write-Host "`n✅ Remote обновлен!" -ForegroundColor Green
    Write-Host "`nНовый remote:" -ForegroundColor Yellow
    git remote -v
    
    Write-Host "`n💡 Теперь можно отправить код:" -ForegroundColor Cyan
    Write-Host "   git push -u origin main" -ForegroundColor White
} else {
    Write-Host "❌ URL не введен" -ForegroundColor Red
}

