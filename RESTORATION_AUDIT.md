# Gallows restoration audit

## Evidence and limits

- The 42 supplied screenshots are all present at `screenshots/IMG_7711.PNG` through `screenshots/IMG_7752.PNG`. They are 1206 × 2622 pixels (402 × 874 points at 3×).
- The table below maps visible screen/state to the corresponding type in the current reconstructed source. These are source counterparts, not claimed original SwiftUI type names: recovered headers expose `LeaderboardManager`, `UserManager`, `AppDelegate`, and `Item`, but no original SwiftUI `View` declarations.
- The original app bundle is available under `Payload/Gallows.app`; `Gallows.zip` contains the bundle, with `Assets.car`, Firebase frameworks, and `GoogleService-Info.plist`. The Firebase project ID is `gallows-d2611`, and its Realtime Database URL is `https://gallows-d2611-default-rtdb.firebaseio.com`.
- The recovered `LeaderboardManager` header directly confirms `globalTop`, `localTop`, `isLoading`, a Firebase `DatabaseReference`, and a local `DataStore`. Read-only inspection of the existing database confirms the root branches `/themes` and `/leaderboard`; no data was written and no Security Rules were changed.
- `/themes` has 27 named children. Each child is a string containing comma-separated, individually quoted words (for example, the stored value is compatible with JSON-array decoding after adding the surrounding brackets). All 27 values decoded as non-empty string arrays with no duplicate words. The database, not the current in-app catalog, is the source of theme names and words.
- `/leaderboard` has UUID-keyed records with the same fields on all nine current records: `id` (string), `playerName` (string), `score` (integer), `words` (integer), and `date` (number). User names, IDs, and score values were intentionally omitted from the audit. The list is queried read-only; no score was submitted.

## Screenshot-to-screen map

| Screenshot | Screen and state visible in the original | Current source counterpart |
|---|---|---|
| `IMG_7711.PNG` | Home, dark appearance, no theme selected | `HomeView`, `MainTabView` |
| `IMG_7712.PNG` | Achievements, dark, open-achievement list at top | `AchievementsView` |
| `IMG_7713.PNG` | Rating, dark, current/best score and global top | `RatingView` |
| `IMG_7714.PNG` | Account, dark, profile statistics and recent games | `AccountView` |
| `IMG_7715.PNG` | Account, dark, scrolled game history and device identifier | `AccountView` |
| `IMG_7716.PNG` | Settings, dark, font size, feedback, theme sync | `SettingsView` |
| `IMG_7717.PNG` | Settings, dark, author/about and reset progress | `SettingsView` |
| `IMG_7718.PNG` | Developer tools, dark, achievement notification preview | `DeveloperToolsView` |
| `IMG_7719.PNG` | Developer tools, dark, notification, appearance, sound and sync controls | `DeveloperToolsView` |
| `IMG_7720.PNG` | Account, dark, edit-player-name state | `AccountView` |
| `IMG_7721.PNG` | Home, dark, theme-selection sheet presented | `HomeView`, `ThemeSelectionView` |
| `IMG_7722.PNG` | Theme-selection sheet, dark, installed themes and select/edit actions | `ThemeSelectionView` |
| `IMG_7723.PNG` | Theme-selection sheet, dark, installed-theme edit mode | `ThemeSelectionView` |
| `IMG_7724.PNG` | Theme-selection sheet, dark, available-theme list | `ThemeSelectionView` |
| `IMG_7725.PNG` | Theme-selection sheet, dark, scrolled edit mode and remove action | `ThemeSelectionView` |
| `IMG_7726.PNG` | Active game, dark, initial word mask and keyboard | `GameView`, `HangmanView` |
| `IMG_7727.PNG` | Active game, dark, revealed letters and remaining-error state | `GameView`, `HangmanView` |
| `IMG_7728.PNG` | Loss result sheet over a dark game | `RoundResultView` |
| `IMG_7729.PNG` | Win result sheet over a dark game | `RoundResultView` |
| `IMG_7730.PNG` | Theme progress, dark, overall and per-theme progress | `ThemesProgressView` |
| `IMG_7731.PNG` | Guessed words, dark, all-themes list with search | `GuessedWordsView` |
| `IMG_7732.PNG` | Achievements, dark, scrolled locked-achievement section | `AchievementsView` |
| `IMG_7733.PNG` | Home, light, no theme selected | `HomeView`, `MainTabView` |
| `IMG_7734.PNG` | Achievements, light, open-achievement list at top | `AchievementsView` |
| `IMG_7735.PNG` | Rating, light, current/best score and global top | `RatingView` |
| `IMG_7736.PNG` | Account, light, profile statistics and recent games | `AccountView` |
| `IMG_7737.PNG` | Account, light, scrolled recent-game history | `AccountView` |
| `IMG_7738.PNG` | Account, light, edit-player-name state | `AccountView` |
| `IMG_7739.PNG` | Settings, light, font size, feedback, theme sync | `SettingsView` |
| `IMG_7740.PNG` | Settings, light, author/about and reset progress | `SettingsView` |
| `IMG_7741.PNG` | Developer tools, light, notification, appearance, sound and sync controls | `DeveloperToolsView` |
| `IMG_7742.PNG` | Developer tools, light, achievement notification preview | `DeveloperToolsView` |
| `IMG_7743.PNG` | Home, light, theme-selection sheet presented | `HomeView`, `ThemeSelectionView` |
| `IMG_7744.PNG` | Theme-selection sheet, light, installed themes | `ThemeSelectionView` |
| `IMG_7745.PNG` | Theme-selection sheet, light, scrolled installed/available themes | `ThemeSelectionView` |
| `IMG_7746.PNG` | Theme-selection sheet, light, installed-theme edit mode | `ThemeSelectionView` |
| `IMG_7747.PNG` | Theme progress, light, overall and per-theme progress | `ThemesProgressView` |
| `IMG_7748.PNG` | Guessed words, light, a selected theme and grouped words with search | `GuessedWordsView` |
| `IMG_7749.PNG` | Active game, light, initial word mask and keyboard | `GameView`, `HangmanView` |
| `IMG_7750.PNG` | Loss result sheet over a light game | `RoundResultView` |
| `IMG_7751.PNG` | Active game, light, revealed letters and remaining-error state | `GameView`, `HangmanView` |
| `IMG_7752.PNG` | Win result sheet over a light game | `RoundResultView` |

## Findings in the current reconstruction

- `ThemeCatalog.themes` supplies a fixed local list and `GameEngine` selects words from it. `ThemeSelectionView` and `ThemesProgressView` also use that catalog directly; there is no remote topic loader or loading/error/empty state.
- `LeaderboardManager` initializes `globalTop` from local JSON, copies local records into the global list on recording, and implements `refresh()` as another local JSON read. It does not use its recovered Firebase reference contract.
- `HomeView` displays the `human` image where the reference shows the app mark; `GameView` draws the gallows with `Canvas`, uses a four-row keyboard, and omits the original image-based composition. The app catalog currently includes `gallow` and `human`; recovered resources also include `gallow-negate` and `human-negate`.
- The existing views omit or materially simplify reference states: the theme picker’s install/remove workflow, the global rating’s score/word switch and current/best summaries, account editing/history/identifier, settings/about/reset sections, achievement open/locked grouping and banner, and guessed-word grouping/search.
- The screenshots show system typography and light/dark variants, system blue/green/red semantics, grouped rounded surfaces, and a compact floating three-item tab control. The layout must be recreated per screen/state rather than by applying one generic card/grid template.

## Implementation plan

1. Finish the evidence audit: recover the original Firebase paths and model fields from local binary data/configuration where possible; keep credentials private and do not write to Firebase.
2. Replace the static theme catalog with a Firebase-backed repository and explicit loading, empty, and error states. Keep only verified cached topics; never use demo topics or words in the app.
3. Restore the leaderboard’s Firebase-backed global data separately from the local player history; implement refresh, sort metrics, loading/error/empty handling, and only use a clearly identified cache where verified.
4. Rebuild each screen against the table above, preserving useful progress/settings/audio logic, using original assets and platform controls only where they match the references.
5. Add focused tests for repository decoding, sorting, empty/error states, and game/view-model behavior without contacting the live database.
6. Run on a simulator matching the screenshot geometry and appearance; capture each implemented screen family and compare side-by-side with its original reference, recording remaining differences rather than claiming unverified parity.

## Implementation constraints

- Use the existing Firebase project and Realtime Database paths `/themes` and `/leaderboard`; do not introduce a second project, Firestore collection, sample data, or alternate paths.
- Decode each `/themes/<name>` value as a quoted comma-separated string array. Validate malformed values explicitly; do not silently substitute local words.
- Decode each leaderboard entry using the verified fields above. Keep local history separate from the remote global ranking. Reads performed for this audit did not mutate the database.
- Keep `GoogleService-Info.plist` out of tracked source changes; include the existing ignored configuration only in the local app bundle/build setup as appropriate.
