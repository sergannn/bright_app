# Афиша концертов (Bright Data)

Flutter-приложение с теми же данными, что и [music.panfilius.ru/brightdata](https://music.panfilius.ru/brightdata/): афиша концертных залов, фильтр по площадкам, детали мероприятия.

## API

Данные загружаются с сервера:
- `GET https://music.panfilius.ru/api/brightdata/calendar-data` — события по датам и площадкам, каталог для поиска
- `GET https://music.panfilius.ru/api/brightdata/event-detail?venue=...&event_url=...` — детали мероприятия (программа, исполнители)

## Запуск

```bash
cd brightdata_app
flutter pub get
flutter run
```

Для конкретной платформы: `flutter run -d chrome`, `flutter run -d android` и т.д.

## Сборка

- Android: `flutter build apk`
- iOS: `flutter build ios`
- Web: `flutter build web`
