# Flutter Performance Lab

**01 · Scroll jank** — Why can updating a small progress bar make scrolling
expensive? Measure the original feed, find where the frame time goes, change
one variable and measure again. The app works offline with 500 local trails.

## Quick start

Use Flutter **3.32.8** (Dart **3.8.1**), a compatible JDK such as 17,
Android SDK platform 35 and a physical Android device with USB debugging.
Use Android Studio to install missing SDK components and review the SDK
licenses. The first build needs internet access for dependencies.

```sh
flutter doctor -v
flutter pub get
flutter devices
export PHONE='replace-with-android-device-id'
flutter run --profile -d "$PHONE" -t lib/main.dart
# Quit with q before launching the reference
flutter run --profile -d "$PHONE" -t lib/main_optimized.dart
```

Both show Trail 001 at 0% through Trail 500 at 100%. Start with the
[lab guide](docs/labs/01-scroll-jank.md) for the two intermediate runs,
DevTools instructions and controlled comparisons. Copy the
[results template](docs/results-template.md) before recording.
Physical measurements are pending. No speedup has been established.

## Architecture

The four main functions select a Stage in [lab.dart](lib/lab.dart).
All share one controller per screen, item geometry, accessible progress
header, row presentation and [score function](lib/feed.dart). A scroll
changes the header every frame that the position changes. Follow the
listener in the screen's build method to see how far that update spreads.

| Entry point under lib/ | Row creation | Score calculation | Listener rebuilds |
| --- | --- | --- | --- |
| main.dart | Eager | During row creation | Header and list |
| main_lazy.dart | Lazy | During row creation | Header and list |
| main_precomputed.dart | Lazy | Once at startup | Header and list |
| main_optimized.dart | Lazy | Once at startup | Header only |

Edit [the exercise](lib/exercise/eager_feed.dart) on your own branch.
Compare with [the lazy implementation](lib/solution/lazy_feed.dart) after
recording your hypothesis. Caching shifts CPU work to launch and retains
500 integers. Check that tradeoff separately.

## Verify and build

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
docker build --platform linux/amd64 --output type=local,dest=build/profiles .
```

The widget suite checks functional equivalence and construction behavior.
The pinned Docker build outputs baseline.apk and optimized.apk under
build/profiles. GitHub Actions runs the checks and retains both profile
APKs for seven days on successful builds. Use a phone and the Flutter CLI
for measurement. Docker only builds the apps.

See [contributing](CONTRIBUTING.md), [agent conventions](AGENTS.md)
and the [MIT license](LICENSE).
