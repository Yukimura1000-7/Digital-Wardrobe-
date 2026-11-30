# Atelier Wardrobe — Flutter client

Клиент приложения «Умный Гардероб»: авторизация, гардероб, рекомендации образов с учётом погоды и настроения, история образов, профиль и настройки.

## Стек

- Flutter / Dart 3, Material 3
- Bloc / Cubit (`flutter_bloc`)
- GoRouter, Dio, GetIt
- Hive для локальных настроек и токенов
- `image_picker`, `cached_network_image`, `intl`
- Шрифты `Fraunces` (display) и `Manrope` (UI) в `assets/fonts`

## Запуск

1. Запустите API (см. корневой [README](../README.md)).
2. Установите зависимости и запустите клиент:

```bash
flutter pub get
flutter run
```

Адрес API по умолчанию:

- macOS/iOS: `http://localhost:5001/api/v1`
- Android-эмулятор: `http://10.0.2.2:5001/api/v1`

Переопределить адрес можно при сборке:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5001/api/v1
```

Для macOS проект собран под deployment target 12.0+.

## Проверки

```bash
flutter analyze
flutter test
flutter build macos --debug
```

## Структура

```text
lib/
  core/                 # DI, API-клиент, роутер, темы, локализация, ошибки
  features/
    auth/               # вход, регистрация, восстановление пароля
    wardrobe/           # список вещей, добавление, детали, фото
    outfits/            # рекомендации, лайки/дизлайки, история
    profile/            # профиль и предпочтения стиля
    weather/            # карточка погоды
    settings/           # тема и язык
```

## Дизайн-система

- Тёплая «ателье»-палитра: крем, терракота, шалфей, сливочное масло.
- 7 тем оформления в `core/theme/app_theme.dart`; цвета доступны через `context.palette`.
- Компоненты в `core/ui`: `BrandLogo`, `AtelierCard`, `BrandButton`, `AppPill`, `EmptyState`, `ScoreRing`, `CategoryArtwork`.
- Логотип в интерфейсе рисуется кодом (`core/ui/brand.dart`) и автоматически перекрашивается под активную тему.
- Статическая macOS-иконка остаётся нейтральной (тёмный squircle с кремовым знаком), чтобы не конфликтовать ни с одной темой.
- Исходники иконки: `assets/brand/`, `macos/Runner/Assets.xcassets/AppIcon.appiconset/`.
- Перегенерировать иконку и PNG для документации:

```bash
python3 frontend/tool/generate_brand_assets.py
```

## Особенности реализации

- Токены сохраняются в Hive; `AuthInterceptor` автоматически обновляет access token и повторяет запрос.
- При старте приложение восстанавливает сессию по сохранённым токенам.
- Список гардероба подгружается постранично; поиск и фильтр по категории сохраняются при прокрутке.
- Все enum-значения API приходят строками (`"Top"`, `"AllYear"`, `"Clear"`), поэтому клиент не зависит от числовых значений в C#.
- Ошибки сети и API показываются человекочитаемо через `core/errors/error_mapper.dart`.
- Добавление вещи: фото можно выбрать сразу; клиент отправляет его в `/wardrobe/analyze-photo`, получает подсказки Ximilar (категория, цвет, стиль, материал, узор) и заполняет форму. Любое поле можно поправить.
- Карточка погоды показывает реальные данные OpenWeather; если ключ недоступен, API подставляет Open-Meteo fallback.
- Для демо-навигации можно указать стартовый маршрут: `flutter run --dart-define=START_ROUTE=/outfits`.
