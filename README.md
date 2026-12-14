# Night Mode Scheduler (Flutter, Android)

Plan your sleep routine: set bedtime and wake-up times, choose the repeat days,
switch schedules on or off, and get a reminder notification at both times.

## Run it

```bash
flutter pub get
flutter run            # phone or emulator, Android 7.0+ (API 24+) recommended
flutter build apk --release
```

Requires Flutter 3.22 or newer (Dart 3.4+) and JDK 17.
If your Flutter version warns that the Android Gradle Plugin / Gradle / Kotlin
versions are too old, raise them in `android/settings.gradle` and
`android/gradle/wrapper/gradle-wrapper.properties`.

## What is already set up for Android

| File | Setting |
|---|---|
| `android/app/src/main/AndroidManifest.xml` | `POST_NOTIFICATIONS` (Android 13+), `SCHEDULE_EXACT_ALARM` (Android 12+), `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `WAKE_LOCK`; the two `flutter_local_notifications` receivers so reminders survive a reboot |
| `android/app/build.gradle` | Java 17, core library desugaring (needed by the notification plugin), R8 shrinking for release builds |
| `android/app/proguard-rules.pro` | Keep rules for the notification plugin |
| `android/app/src/main/res/raw/keep.xml` | Stops the resource shrinker removing the notification icon |
| `android/app/src/debug` and `profile` manifests | `INTERNET` for hot reload / debugging |

Runtime permissions are requested in the app: notifications when the app
starts, and the exact-alarm setting the first time you save an active schedule.
If exact alarms are refused, reminders still arrive, but Android may delay
them by a few minutes.

Before publishing, change `applicationId` / `namespace` (`com.nightmode.scheduler`)
if you want your own id, and replace the debug signing config in
`android/app/build.gradle`.

## Code layout

```
lib/
  main.dart                    app start-up, system bars, wiring
  core/                        colours, theme, time/date helpers
  models/sleep_schedule.dart   data class + JSON
  services/                    local storage, notifications
  controllers/                 ScheduleController (ChangeNotifier) + ScheduleScope
  screens/                     Home shell, My Schedule, New/Edit schedule
  widgets/                     reusable pieces: header, day selector, card,
                               neon buttons, bottom nav, moon art
test/                          unit tests for the model and helpers
```

State uses only Flutter built-ins (`ChangeNotifier`, `ListenableBuilder`,
`InheritedWidget`), so the only packages are `shared_preferences`,
`flutter_local_notifications` and `timezone`.

## Using the app

- Tap a day to see which schedules repeat on it (the others fade).
- Tap a card to edit it, flip the switch to turn it on or off, swipe left to delete (with Undo).
- Tap the lime **+** to add a schedule.
- The calendar icon jumps back to today.
- Home, Classes, Alarms and Settings are placeholders for later.
