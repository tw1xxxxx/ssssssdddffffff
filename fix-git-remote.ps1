# Скрипт для исправления неверного Git remote в VS Code
Write-Host "🔧 Исправление Git remote репозитория..." -ForegroundColor Cyan

# Проверяем текущий remote
Write-Host "`n📋 Текущий remote:" -ForegroundColor Yellow
git remote -v

Write-Host "`n❓ Что вы хотите сделать?" -ForegroundColor Yellow
Write-Host "1. Изменить URL существующего remote (origin)" -ForegroundColor White
Write-Host "2. Удалить текущий remote и добавить новый" -ForegroundColor White
Write-Host "3. Просто показать текущие настройки" -ForegroundColor White

$choice = Read-Host "`nВыберите вариант (1-3)"

switch ($choice) {
    "1" {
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
    "2" {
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
    "3" {
        Write-Host "`n📋 Текущие настройки Git:" -ForegroundColor Yellow
        git remote -v
        Write-Host "`n📋 Конфигурация:" -ForegroundColor Yellow
        git config --list | Select-String "remote"
    }
    default {
        Write-Host "❌ Неверный выбор" -ForegroundColor Red
    }
}

Write-Host "`n💡 Совет: Перезапустите VS Code после изменения remote" -ForegroundColor Cyan

