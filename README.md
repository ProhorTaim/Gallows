# Gallows (восстановленная версия)

Восстановленный iOS-проект игры Gallows 4.3.1, собранный по Mach-O бинарнику, IPA-ресурсам и 42 снимкам реального приложения.

## Открытие в Xcode

1. На macOS откройте `GallowsApp/Gallows.xcodeproj`.
2. Выберите устройство или iOS Simulator.
3. Цель сборки: iOS 17 или новее.
4. Bundle Identifier: `ru.prohortaim.Gallows`.
5. При открытии Xcode загрузит Firebase iOS SDK как Swift Package.

Приложение запускается без Firebase: локальный прогресс, достижения, темы и локальный рейтинг сохраняются в Documents.

## Структура

- `GallowsApp/Gallows.xcodeproj` — нативный app target.
- `GallowsApp/Assets.xcassets` — восстановленные assets и app icon.
- `GallowsApp/Resources` — исходные CAF-звуки. Firebase-конфигурация не подключена к app target по умолчанию.
- `GallowsRestored/Sources/Gallows/Models` — модели данных.
- `GallowsRestored/Sources/Gallows/Services` — игровая логика, хранение, пользователь и рейтинг.
- `GallowsRestored/Sources/Gallows/Views` — SwiftUI-интерфейс.
- `Payload` и `Gallows.zip` — неизменённые исходные артефакты IPA.
- `screenshots` — исходные снимки интерфейса.
- `extracted_assets` и `recovered/assets_car` — извлечённые ресурсы Assets.car.

## Firebase

Конфигурация Firebase из IPA не включена в Xcode target. Для подключения используйте собственный `GoogleService-Info.plist` и добавьте его в Copy Bundle Resources.

Если в bundle есть `GoogleService-Info.plist`, приложение инициализирует Firebase и включает офлайн-пersistence для Firestore. Без конфигурации работает полностью локально. Реальная пользовательская база не используется в восстановительных операциях.

Не публикуйте новый проект с реальными ключами или изменяйте привязку Firebase без необходимости.

## Локальная проверка

Агент работает в Linux, поэтому здесь нельзя запустить Xcode или iOS Simulator. На Mac выполните:

```bash
xcodebuild -project GallowsApp/Gallows.xcodeproj \
  -scheme Gallows \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  build
```

Модульные проверки игровой логики находятся в Swift Package:

```bash
cd GallowsRestored
swift test
```
