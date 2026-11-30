# Smart Wardrobe (Digital Wardrobe)

Приложение для оцифровки гардероба и подбора образов с учётом настроения и погоды: REST API на .NET и клиент на Flutter.

Краткий обзор возможностей и пробелов проекта — в файле [SUMMARY.md](SUMMARY.md).

## Стек

| Слой | Технологии |
|------|------------|
| API | ASP.NET Core 8, MediatR, EF Core, Serilog, JWT |
| Данные | PostgreSQL, Redis |
| Клиент | Flutter (Bloc/Cubit, GoRouter, Dio, GetIt, Hive) |
| Инфраструктура | Docker / Docker Compose (при наличии `docker-compose.yml`) |

## Структура репозитория

```
src/
  SmartWardrobe.Domain/          # сущности, enum, value objects
  SmartWardrobe.Application/     # команды, запросы, DTO, сервисы
  SmartWardrobe.Infrastructure/  # EF Core, Redis, файлы, внешние API
  SmartWardrobe.API/             # контроллеры, middleware
  SmartWardrobe.Marketplace/     # заготовка под маркетплейс (пока без реализации)
frontend/                        # Flutter-приложение
tests/                           # юнит- и интеграционные тесты
docs/presentation/               # материалы для презентаций
```

## Требования

- [.NET SDK 8](https://dotnet.microsoft.com/download/dotnet/8.0) (в `global.json` указана версия SDK; при необходимости сработает `rollForward`)
- [Docker](https://docs.docker.com/get-docker/) (для Compose)
- [Flutter](https://docs.flutter.dev/get-started/install) (для мобильного/десктопного клиента)
- Локально: PostgreSQL и Redis **или** только Docker Compose

## Быстрый старт (Docker)

Если `docker-compose.yml` присутствует в рабочей копии, из корня репозитория:

```bash
docker compose up -d --build
```

API будет доступен по адресу **http://localhost:5001** (префикс маршрутов: `/api/v1/...`).

- PostgreSQL с хоста: порт **5433** (маппинг на контейнерный 5432)
- Redis: **6379**

Миграции БД в режиме Development применяются при старте API автоматически.

### Погода (OpenWeather)

Ключ API в репозитории не хранится. Задайте его через переменную окружения (без ключа погода просто отключается, остальное приложение работает):

```bash
export WeatherApi__ApiKey="ваш_ключ_openweathermap"
```

Либо пропишите в пользовательских секретах / переменных окружения для сервиса `api`.

Если ключ OpenWeather отклонён, API автоматически использует бесплатный Open-Meteo fallback, чтобы погода в интерфейсе продолжала работать.

### Распознавание одежды по фото (Ximilar)

Flutter отправляет фото на `POST /api/v1/wardrobe/analyze-photo`, а API уже обращается к Ximilar. Токен никогда не попадает в клиент.

```bash
export Ximilar__ApiToken="ваш_токен_ximilar"
```

Сервис использует Ximilar **Photo Tagging** и **Dominant Colors**. Если на тарифе Ximilar включён Fashion Tagging, его можно подключить отдельно; текущая реализация не зависит от платного fashion-эндпоинта.

Для локального запуска можно положить токены в `src/SmartWardrobe.API/appsettings.Local.json` — файл уже добавлен в `.gitignore`:

```json
{
  "Ximilar": { "ApiToken": "..." },
  "WeatherApi": { "ApiKey": "..." }
}
```

### Восстановление пароля

По умолчанию код восстановления **не возвращается** в ответе API: предполагается отправка по email. Пока отправка не реализована, для локальной демонстрации можно включить dev-режим (он уже включён в `appsettings.Development.json`):

```bash
export ASPNETCORE_ENVIRONMENT=Development
export PasswordReset__ReturnCodeInResponse=true
```

Не включайте `ReturnCodeInResponse` в продакшене: это позволяет сбросить пароль любого аккаунта.

## Локальная разработка API без Docker

1. Поднимите PostgreSQL (порт **5432**) и Redis (**6379**) или измените строки подключения в конфигурации.
2. При необходимости скорректируйте `ConnectionStrings` в `src/SmartWardrobe.API/appsettings.json` или через переменные окружения (`ConnectionStrings__DefaultConnection`, `ConnectionStrings__Redis`).
3. Из папки API:

```bash
cd src/SmartWardrobe.API
dotnet run
```

По умолчанию `launchSettings.json` поднимает API на `http://localhost:5001`, что совпадает с адресом Flutter-клиента. При необходимости адрес можно переопределить через `ASPNETCORE_URLS` и `--dart-define=API_BASE_URL=...`.

Swagger в режиме Development: обычно `/swagger`.

## Клиент Flutter

```bash
cd frontend
flutter pub get
flutter run
```

Адрес API по умолчанию: `http://localhost:5001/api/v1` для macOS/iOS и `http://10.0.2.2:5001/api/v1` для Android-эмулятора. Для физического устройства или другого порта:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5001/api/v1
```

Для macOS требуется deployment target 12.0+ (уже настроен в `frontend/macos/Podfile` и проекте Runner).

## Переменные окружения (часто используемые)

| Переменная | Назначение |
|------------|------------|
| `ConnectionStrings__DefaultConnection` | Npgsql-строка к PostgreSQL |
| `ConnectionStrings__Redis` | хост:порт Redis |
| `JwtSettings__Secret` (и прочие `JwtSettings__*`) | JWT |
| `WeatherApi__ApiKey` | ключ OpenWeatherMap |
| `PasswordReset__ReturnCodeInResponse` | dev-демо: возвращать код сброса в ответе (только локально) |

## Промо-ролик

Готовый моушен-ролик: `docs/video/atelier-wardrobe-promo.mp4` (28 секунд, 1080×1080, со звуком).

Пересобрать локально (нужны Python + Pillow + ffmpeg):

```bash
python3 docs/video/generate_promo.py
python3 docs/video/generate_soundtrack.py
cd docs/video
ffmpeg -y -framerate 30 -i frames/frame_%04d.png -i soundtrack.wav \
  -vf "fade=t=out:st=27.0:d=1.0" -c:v libx264 -crf 18 -pix_fmt yuv420p \
  -c:a aac -b:a 128k -shortest atelier-wardrobe-promo.mp4
```

## Тесты

```bash
# Юнит-тесты (не требуют базы данных)
dotnet test tests/SmartWardrobe.UnitTests

# Интеграционные тесты (нужен запущенный Docker для Testcontainers)
dotnet test tests/SmartWardrobe.IntegrationTests

# Клиент
cd frontend && flutter test
```
