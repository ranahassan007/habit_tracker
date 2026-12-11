<p align="center">
  <img src="assets/images/logo.png" alt="Habit Tracker logo" width="110">
</p>

<h1 align="center">Habit Tracker</h1>

<p align="center">
  A modern Flutter app to build good habits one day at a time: check habits off, grow your streaks and get smart daily reminders.
  <br>
  Everything is stored on your phone, so it works offline and stays private.
</p>

---

## Features

- **Habits** with your own name, icon (15 to choose from) and colour (8).
- **Daily check-ins** with one tap, and a **7-day strip** to catch up on earlier days.
- **Streaks:** current and best streak. A streak stays alive until the day ends.
- **Progress card** with a ring showing how many habits are done for the chosen day.
- **Smart daily reminders:** a notification at the time you choose, and no reminder when you already did the habit that day.
- **Habit details:** completion rate for the last 30 days, a month calendar where you can fix any past day, and a chart of the last 8 weeks.
- **Edit** any habit, and **delete** with a confirmation prompt (swipe or use the bin).
- **Settings:** light, dark or system theme, a test notification, and delete all data.
- **About page** with a description, how to use the app and developer contact.
- **Bottom navigation bar** on every page, plus a custom logo, app icon and splash screen.

## Screenshots

_Add screenshots here: create a `screenshots` folder, put your images in it, and replace this line with a table like the one below._

| Home | Details | Dark mode | About |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/home.png" width="200"> | <img src="screenshots/details.png" width="200"> | <img src="screenshots/home_dark.png" width="200"> | <img src="screenshots/about.png" width="200"> |

## Built with

| Package | Used for |
|---|---|
| [Flutter](https://flutter.dev) | The app and its Material 3 design |
| `flutter_riverpod` | State management (`AsyncNotifier` and `Notifier`) |
| `sqflite` + `path` | Local SQLite database |
| `flutter_local_notifications` + `timezone` + `flutter_timezone` | Daily reminders at the right local time |
| `shared_preferences` | Saving the theme |
| `intl` | Dates |
| `flutter_launcher_icons` + `flutter_native_splash` | App icon and splash screen |

## Run it

You need Flutter installed (see [flutter.dev/install](https://flutter.dev/install)).

```
git clone https://github.com/ranahassan007/habit_tracker.git
cd habit_tracker
flutter pub get
flutter run
```

To build an APK:

```
flutter build apk --release
```

## Project structure

```
lib/
├── main.dart                    # app start (ProviderScope)
├── app.dart                     # theme and app setup
├── data/
│   └── database_helper.dart     # all SQL lives here
├── logic/
│   └── streaks.dart             # streaks, completion rate, weekly counts
├── models/
│   ├── habit.dart
│   └── habit_style.dart         # icons and colours
├── providers/
│   ├── habits_provider.dart     # habits + check-ins (AsyncNotifier)
│   └── theme_provider.dart      # light / dark / system
├── services/
│   └── notification_service.dart
├── screens/                     # main (bottom bar), home, add/edit,
│                                # habit details, settings, about
├── utils/                       # dates, brand constants, reminder flow
└── widgets/                     # habit tile, calendar, weekly bars,
                                 # progress card, week strip, logo
```

## What I practised

- State management with Riverpod: `ProviderScope`, `AsyncNotifier`, `Notifier`, `ref.watch` and `ref.read`.
- Date maths: streaks, completion rate and weekly counts, written without daylight-saving bugs.
- Scheduling daily notifications and making them "smart".
- A custom calendar widget and a simple bar chart.
- SQLite with several tables, plus nested navigation with a persistent bottom bar.

## Developer

Developed by **RHproductions**. GitHub: [@ranahassan007](https://github.com/ranahassan007)
