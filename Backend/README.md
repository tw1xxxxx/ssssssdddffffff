# Backend - Единый проект (API + React)

Этот проект объединяет Backend API и React приложение в один проект.

## Структура

```
Backend/
├── ClientApp/              # React приложение
│   ├── src/               # Исходный код React
│   ├── public/            # Публичные файлы
│   └── package.json       # Зависимости React
├── Controllers/           # API контроллеры
│   └── FilesController.cs # Сохранение JSON файлов
├── wwwroot/              # Статические файлы
│   ├── build/            # Production build React
│   └── *.json           # JSON файлы данных (theme.json, menu.json и т.д.)
└── Program.cs            # Автоматически запускает React в development
```

## Быстрый старт

### 1. Скопируйте React файлы

Выполните из корня проекта:

```powershell
.\copy-react-to-backend.ps1
```

Или вручную:
```powershell
Copy-Item "src" -Destination "Backend\ClientApp\src" -Recurse -Force
Copy-Item "public" -Destination "Backend\ClientApp\public" -Recurse -Force
Copy-Item "package.json" -Destination "Backend\ClientApp\package.json" -Force
```

### 2. Установите зависимости

```bash
cd Backend/ClientApp
npm install
```

### 3. Запустите проект

```bash
cd Backend
dotnet run
```

**Готово!** Backend автоматически:
- ✅ Запустит React dev server
- ✅ Проксирует все запросы
- ✅ API работает на `/api/*`

Откройте: **https://localhost:7227**

## Как это работает

### Development режим

1. Backend запускается на `https://localhost:7227`
2. Backend автоматически запускает React dev server на `http://localhost:3000`
3. Все запросы (кроме `/api/*`) проксируются к React
4. API доступно на `/api/files/*`

### Production режим

1. Соберите React: `cd ClientApp && npm run build`
2. Скопируйте build: `Copy-Item "ClientApp\build\*" -Destination "wwwroot\build\" -Recurse -Force`
3. Запустите Backend: `dotnet run --configuration Release`
4. Backend раздает статические файлы из `wwwroot/build`

## API Endpoints

- `POST /api/files/{filename}` - Сохранить JSON файл
- `GET /api/files/list` - Список всех JSON файлов

## Преимущества

✅ **Один проект** - все вместе
✅ **Один сервер** - Backend запускает React автоматически  
✅ **Простое развертывание** - один процесс
✅ **Нет сторонних серверов** - все встроено
✅ **Работает на хосте** - API и фронтенд на одном домене

## Требования

- .NET 8.0 SDK
- Node.js и npm
- React файлы в `Backend/ClientApp/`
