# Recipe Explorer

A Flutter recipe discovery application built with TheMealDB API.

## Student information
- **Student name:** Tamang Nischala
- **Student ID:** 2024891095
- **App name:** Recipe Explorer

## Features
- Browse meal categories
- Browse meals in a selected category
- View recipe image, name, category, area, ingredients, measures, and instructions
- Search meals by name
- Save and remove favorite recipes locally with SharedPreferences
- Navigate between Home, Search, and Favorites
- Loading, error, empty, and retry states
- About dialog with student information

## Requirements
- Flutter SDK (Dart SDK constraint: `>=3.3.0 <4.0.0`)
- Android Studio / Android SDK or another supported Flutter target
- Internet connection

## Run the project
From the project root:

```bash
flutter doctor
flutter pub get
flutter analyze
flutter test
flutter run
```

## API
The app uses TheMealDB API:
`https://www.themealdb.com/api/json/v1/1`

The Android app requires internet permission, which is declared in
`android/app/src/main/AndroidManifest.xml`.

## Screenshots
Add application screenshots here, for example:

```markdown
![Home screen](screenshots/home.png)
![Recipe details](screenshots/recipe_details.png)
```
