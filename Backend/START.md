# Быстрый старт - Все в одном проекте

## Вариант 1: Автоматический запуск (рекомендуется)

### 1. Скопируйте React файлы в Backend/ClientApp

```powershell
# Из корня проекта
Copy-Item "src" -Destination "Backend\ClientApp\src" -Recurse
Copy-Item "public" -Destination "Backend\ClientApp\public" -Recurse
Copy-Item "package.json" -Destination "Backend\ClientApp\package.json"
Copy-Item "package-lock.json" -Destination "Backend\ClientApp\package-lock.json" -ErrorAction SilentlyContinue
```

### 2. Установите зависимости

```bash
cd Backend/ClientApp
npm install
```

### 3. Запустите Backend

```bash
cd Backend
dotnet run
```

Backend автоматически:
- Запустит React dev server
- Проксирует запросы
- API будет на `/api/*`

Откройте: **https://localhost:7227**

## Вариант 2: Ручной запуск React (если автоматический не работает)

### Терминал 1 - Backend:
```bash
cd Backend
dotnet run
```

### Терминал 2 - React:
```bash
cd Backend/ClientApp
npm start
```

Откройте: **https://localhost:7227**

## Production сборка

### 1. Соберите React:

```bash
cd Backend/ClientApp
npm run build
```

### 2. Скопируйте build в wwwroot:

```powershell
# Из папки Backend
Copy-Item "ClientApp\build\*" -Destination "wwwroot\build\" -Recurse -Force
```

### 3. Запустите Backend:

```bash
cd Backend
dotnet run --configuration Release
```

## Структура после миграции

```
Backend/
├── ClientApp/           # React приложение
│   ├── src/
│   ├── public/
│   └── package.json
├── Controllers/         # API
│   └── FilesController.cs
├── wwwroot/            # Статические файлы
│   ├── build/         # Production React build
│   └── *.json        # JSON файлы данных
└── Program.cs         # Точка входа
```

## Преимущества

✅ Один проект - все вместе
✅ Один сервер для всего
✅ Простое развертывание
✅ Нет необходимости в файловом сервере
✅ API и фронтенд на одном домене

