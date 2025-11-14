# Скрипт для полной переинициализации Git репозитория
Write-Host "🔄 Полная переинициализация Git репозитория..." -ForegroundColor Cyan
Write-Host "⚠️  ВНИМАНИЕ: Это удалит всю историю коммитов и настройки Git!" -ForegroundColor Yellow
Write-Host ""

$confirm = Read-Host "Продолжить? (y/N)"
if ($confirm -ne "y" -and $confirm -ne "Y") {
    Write-Host "Отменено." -ForegroundColor Yellow
    exit
}

# Проверяем наличие .git папки
if (Test-Path ".git") {
    Write-Host "`n🗑️  Удаление существующего Git репозитория..." -ForegroundColor Yellow
    Remove-Item -Path ".git" -Recurse -Force
    Write-Host "✅ Старый Git репозиторий удален" -ForegroundColor Green
} else {
    Write-Host "`nℹ️  Git репозиторий не найден" -ForegroundColor Gray
}

# Инициализируем новый репозиторий
Write-Host "`n🆕 Инициализация нового Git репозитория..." -ForegroundColor Yellow
git init

Write-Host "`n✅ Git репозиторий переинициализирован!" -ForegroundColor Green

# Спрашиваем про remote
Write-Host "`n❓ Хотите добавить remote репозиторий сейчас? (y/N)" -ForegroundColor Yellow
$addRemote = Read-Host

if ($addRemote -eq "y" -or $addRemote -eq "Y") {
    Write-Host "`nВведите URL репозитория:" -ForegroundColor Yellow
    Write-Host "Пример: https://github.com/username/repository.git" -ForegroundColor Gray
    $remoteUrl = Read-Host "URL"
    
    if ($remoteUrl) {
        git remote add origin $remoteUrl
        Write-Host "`n✅ Remote добавлен!" -ForegroundColor Green
        Write-Host "`nТекущие настройки:" -ForegroundColor Yellow
        git remote -v
    }
}

Write-Host "`n📝 Следующие шаги:" -ForegroundColor Cyan
Write-Host "   1. Добавьте файлы: git add ." -ForegroundColor White
Write-Host "   2. Создайте первый коммит: git commit -m 'Initial commit'" -ForegroundColor White
if (-not $remoteUrl) {
    Write-Host "   3. Добавьте remote: git remote add origin <URL>" -ForegroundColor White
    Write-Host "   4. Отправьте на сервер: git push -u origin main" -ForegroundColor White
} else {
    Write-Host "   3. Отправьте на сервер: git push -u origin main" -ForegroundColor White
}

