# Интеграция React и ASP.NET Core в один проект

## Структура проекта

```
Backend/
├── ClientApp/              # React приложение
│   ├── src/
│   ├── public/
│   ├── package.json
│   └── ...
├── Controllers/            # API контроллеры
│   └── FilesController.cs
├── wwwroot/                # Статические файлы
│   ├── build/             # Production build React (копируется после npm run build)
│   └── *.json             # JSON файлы данных
├── Program.cs             # Точка входа
└── Backend.csproj        # Файл проекта
```

## Миграция React приложения

### 1. Скопируйте файлы React в Backend/ClientApp

Скопируйте следующие папки и файлы из корня проекта в `Backend/ClientApp/`:
- `src/` → `Backend/ClientApp/src/`
- `public/` → `Backend/ClientApp/public/`
- `package.json` → `Backend/ClientApp/package.json`
- `package-lock.json` → `Backend/ClientApp/package-lock.json`

### 2. Обновите package.json в ClientApp

В `Backend/ClientApp/package.json` добавьте настройку proxy (опционально):

```json
{
  "name": "restaurant-website",
  "version": "0.1.0",
  "private": true,
  "proxy": "https://localhost:7227",
  ...
}
```

### 3. Установите зависимости

```bash
cd Backend/ClientApp
npm install
```

## Запуск проекта

### Development режим

Запустите только Backend проект:

```bash
cd Backend
dotnet run
```

Backend автоматически:
1. Запустит React dev server на порту 3000
2. Проксирует все запросы к React приложению
3. API будет доступен на `/api/*`

Откройте в браузере: `https://localhost:7227`

### Production режим

1. Соберите React приложение:

```bash
cd Backend/ClientApp
npm run build
```

2. Скопируйте build в wwwroot:

```bash
# Windows PowerShell
Copy-Item -Path "ClientApp\build\*" -Destination "wwwroot\build\" -Recurse -Force

# Или вручную скопируйте содержимое ClientApp/build в Backend/wwwroot/build
```

3. Запустите Backend:

```bash
cd Backend
dotnet run --configuration Release
```

## Как это работает

### Development
- Backend запускается на `https://localhost:7227`
- React dev server запускается автоматически на `http://localhost:3000`
- Все запросы проксируются через Backend
- API доступен на `/api/*`
- React доступен на всех остальных путях

### Production
- Backend раздает статические файлы из `wwwroot/build`
- API доступен на `/api/*`
- Все остальные запросы отдают `index.html` (SPA routing)

## Преимущества

✅ Все в одном проекте
✅ Один сервер для всего
✅ Нет необходимости в отдельном файловом сервере
✅ Простое развертывание
✅ API и фронтенд на одном домене

