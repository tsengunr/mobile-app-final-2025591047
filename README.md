<p>
  <img src="assets/icons/app_icon.png" width="96" alt="Chrome Plate application icon">
</p>

# Chrome Plate

Chrome Plate is a Flutter recipe discovery app. Browse meal categories and cuisines, find recipes by name, and save favorites for another day.

## Developer

| Field | Details |
| --- | --- |
| Developer | Bayarsaikhan Tsenguun |
| Student ID | 2025591047 |
| University | Kyungsung University |
| Department | Global IT Engineering |
| Course | Mobile App Programming (final project) |

## Application screenshots

Captured from the running Linux desktop app in a 440 × 880 window using live TheMealDB data.

| Home | Search | Recipe details |
| :---: | :---: | :---: |
| <a href="docs/screenshots/home.png"><img src="docs/screenshots/home.png" width="220" alt="Home screen with random discovery and recipe categories"></a> | <a href="docs/screenshots/search.png"><img src="docs/screenshots/search.png" width="220" alt="Meal search results"></a> | <a href="docs/screenshots/recipe-details.png"><img src="docs/screenshots/recipe-details.png" width="220" alt="Recipe photo, tutorial link, and ingredient checklist"></a> |

| Favorites | Cuisine filtering | Dark mode |
| :---: | :---: | :---: |
| <a href="docs/screenshots/favorites.png"><img src="docs/screenshots/favorites.png" width="220" alt="Favorites screen with a saved recipe"></a> | <a href="docs/screenshots/cuisines.png"><img src="docs/screenshots/cuisines.png" width="220" alt="Recipes filtered by cuisine"></a> | <a href="docs/screenshots/dark-mode.png"><img src="docs/screenshots/dark-mode.png" width="220" alt="Chrome Plate in dark mode"></a> |

[View the rest of the recipe, including the cooking instructions.](docs/screenshots/recipe-instructions.png)

## Core features

- Browse meal categories in a grid and open the recipes in each category.
- Search for meals by name and move between Home, Search, and Favorites using the bottom navigation.
- View recipe photos, category and cuisine, measured ingredients, and cooking instructions.
- Add or remove favorites on the recipe screen. Saved meals persist locally between launches.
- See loading, empty, and error states, with retry controls for failed requests.
- Open the About screen for developer and project information.

## Bonus features

- **Random meal discovery** opens a recipe from the Surprise me button.
- **Cuisine filtering** lists meals from the selected cuisine.
- **Persistent dark mode** remembers the selected theme between launches.
- **YouTube cooking tutorials** open externally when a recipe includes a supported YouTube link.
- **Pull-to-refresh** reloads the Home categories and category recipe lists.

The recipe screen also includes an interactive ingredient checklist with a preparation count. Layouts adapt to different screen widths.

## Technology stack

- Flutter 3.47.2 (stable) and Dart 3.13.2 were used for verification. The project declares Dart `^3.13.2`.
- TheMealDB API supplies recipe data and images. The Dart `http` package handles API requests.
- SharedPreferences stores favorites and the theme preference locally. URL Launcher opens YouTube links.

## Installation and running

Install Flutter and select a target supported by your host. Android requires the Android SDK and either a running emulator or a connected device with USB debugging enabled. Recipe discovery requires an internet connection.

```sh
git clone https://github.com/tsengunr/mobile-app-final-2025591047.git
cd mobile-app-final-2025591047
flutter pub get
flutter devices
flutter run
```

If multiple devices are listed, select one with `flutter run -d <device-id>`. For Linux desktop, use `flutter run -d linux`.

## Project structure

```text
lib/
├── main.dart       App entry point and theme state
├── models/         Meal and category data models
├── services/       TheMealDB requests and local preferences
├── screens/        Home, Search, Favorites, cuisines, recipes, and About
├── widgets/        Shared cards, headings, and screen states
└── theme/          Chrome Editorial colors, typography, and spacing
assets/
├── icons/          Application logo and launcher icon artwork
└── images/         Developer profile photo
test/               Unit and widget tests, including navigation and app flows
docs/screenshots/   Application screenshots
```

The repository includes Flutter targets for Android, iOS, Linux, macOS, Windows, and web.

## Testing and verification

```sh
flutter analyze
flutter test --reporter expanded
```

- **Static analysis** reported zero issues.
- **Automated tests** passed all 70 tests.
- **Native verification** included a successful Linux release build and a Linux runtime session for the screenshots. Android build and runtime verification are pending because Flutter could not locate an Android SDK. iOS runtime verification is also pending.

## Attribution

Recipe data and meal and category images are provided by [TheMealDB](https://www.themealdb.com/).
