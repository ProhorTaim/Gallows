# Отчёт о реверс-инжиниринге

## Подтверждённые данные

- Бинарник: Mach-O 64-bit ARM64, cryptid = 0.
- Платформа: iOS 17, SDK сборки iPhoneOS 26.4.
- Bundle: `ru.prohortaim.Gallows`, version 4.3.1, build 9.
- Основной фреймворк интерфейса: SwiftUI; также присутствует UIKit.
- Найденные имена типов: `GallowsApp`, `ContentView`, `MainTabView`, `HomeView`, `GameView`, `HangmanView`, `ThemeSelectionView`, `ThemesProgressView`, `AchievementsView`, `AchievementBannerView`, `AccountView`, `RatingView`, `SettingsView`, `DeveloperToolsView`, `GuessedWordsView`, `APIService`, `DataStore`, `UserManager`, `LeaderboardManager`, `Item`.
- Флаговые поля опубликованного состояния подтверждены по строкам Mach-O: `activeDestination`, `activeModal`, `currentWord`, `gameProgress`, `selectedMetric`, `selectedTheme`, `themesProgress`, `wordsForTheme`, `showAchievementBanner`, `showErrorModal`, `showGameView`, `showLoseModal`, `showSettingsView`, `showThemeSheet`, `showWinModal`.
- `UserManager` содержит `playerName` и `deviceID`.
- `LeaderboardManager` содержит `globalTop`, `localTop`, `isLoading`, Firebase `FIRDatabaseReference` и `DataStore` для локального массива лидеров.

## Ресурсы

Оригинальные изображения извлечены из существующего Assets.car: `gallow`, `gallow-negate`, `human`, `human-negate`, SVG-иконка и варианты app icon. В проект включены PNG-варианты для `gallow`, `human` и app icon.

Сохраняются и включены оригинальные CAF-файлы:

- `key_press_click.caf`
- `payment_success.caf`
- `payment_failure.caf`
- `fail.caf`
- `victory.caf`

Полное повторное извлечение всех renditions Assets.car ограничено несовместимой локальной cartool-конфигурацией и отсутствием macOS/Asset Catalog инструментария. Уже извлечённые ресурсы сохранены и скопированы в Xcode asset catalog только в подтверждённых вариантах.

## Реконструированные элементы

На основе 42 скриншотов реконструированы навигационная структура из трёх вкладок, главная страница, выбор темы в виде sheet, экран игры с русской раскладкой, экран победы/поражения, аккаунт, достижений, прогресс тем, рейтинг и настройки. Состояния тёмной и светлой темы сохранены через системные ColorScheme и оригинальные отступы/карточки по снимкам.

Названия тем в каталоге частично видны на скриншоте: Планеты спутники, Профессии, Птицы, Растения, Реки России, Рыбы, Созвездия, Спорт, Тест и Химические элементы. Остальные конкретные наборы слов являются реконструкцией.

## Ограничения и предположения

- Машинный код не даёт оригинальный исходный Swift-проект или точные наборы слов.
- Формула 100 − 10 за ошибку − 15 за подсказку − минимум 10 сохранена из существующей реконструкции, поскольку прямого доказательства в ресурсах нет.
- Подписи подсказок на скриншоте указывают “−5 очков” и “−20 очков”; числовая формула из предыдущей реконструкции сохранена без необоснованного изменения.
- Firebase-схема (`globalTop/localTop`, коллекции и имена полей) не реконструируется как доказанная схема: сетевой рейтинг реализован локально с безопасным optional Firebase запуском.
- Точная серверная синхронизация тем не вызывается и не изменяет удалённые данные.
