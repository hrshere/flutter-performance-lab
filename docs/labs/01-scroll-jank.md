# Lab 01 · Scroll jank

Can a progress indicator make a list expensive to scroll? Record a baseline,
locate the work, change one thing, then repeat the recording. The workload is
synthetic. Your device may meet every frame deadline.

## Measure on a physical Android phone

Use Flutter 3.32.8. Enable USB debugging and authorize the development machine.
Keep the same phone, OS, portrait orientation, text scale, power settings,
refresh rate, app revision and 500 trails throughout. Disable adaptive refresh
if possible. Record the actual rate and flag runs where it changes. Start with
a cool phone and let it cool between rounds. Keep screen recording off.

Run from the project root in a POSIX shell. Replace the device ID with the
physical Android ID printed by the first command.

```sh
flutter devices
export PHONE='replace-with-device-id'
flutter --version
flutter pub get
flutter run --profile -d "$PHONE" -t lib/main.dart
```

1. Open the DevTools link printed by Flutter. Select **Performance**. Leave
   enhanced tracing and overlays off. Check that Trail 001 and 0% appear.
2. Warm up for 10 seconds using the gesture below. Scroll back to the very
   top, wait for motion to stop, then clear the timeline.
3. Start recording if paused. Using a timer, drag up once each second for
   **10 seconds**. Start at screen center horizontally and 75% down the
   screen. Drag to 30% down over half a second and hold briefly before release
   to avoid a fling. Repeat ten times. Stop recording immediately. Use the
   same ten-second interval beginning with the first drag for analysis.
   Record the last visible trail and progress to spot inconsistent gestures.
4. In the frames chart select slow frames and inspect the **UI** and
   **Raster** durations and corresponding timeline events. Export the
   recording and save a screenshot showing the selected frame and durations.
   Label both with stage and round. Verify that the full interval survived
   timeline buffering. If incomplete, discard and repeat.
5. Quit with `q`. Launch the next target below and repeat from step 1.
   Collect at least three rounds per stage. Reverse stage order in the
   second round to help detect thermal drift. Keep raw runs and compare
   medians using the [results sheet](../results-template.md).

The frame budget in milliseconds is **1000 / refresh rate in Hz**. At 60 Hz
it is roughly 16.67 ms, at 90 Hz 11.11 ms and at 120 Hz 8.33 ms. UI and
raster stages can overlap across frames. Compare each to the budget separately.
For this lab count a frame once as janky if either duration exceeds the budget.
Pair durations by frame ID and count frames starting inside the window.
Report the total frame count too. This threshold is a diagnostic proxy for
missed display deadlines. If DevTools uses a different threshold, count from
the frame timings instead of relying on colors.

## Diagnose and change one variable

Before reading the reference implementation, inspect
`lib/exercise/eager_feed.dart` and `lib/lab.dart`. Which widgets does the scroll
listener rebuild? How often does `scoreFor` run? Try changing the exercise on
a separate branch, keeping the same keys, item extent, scores and progress.
Use the unchanged revision for the reference comparisons.

Run these separately, quitting each session before launching the next.

```sh
flutter run --profile -d "$PHONE" -t lib/main_lazy.dart
flutter run --profile -d "$PHONE" -t lib/main_precomputed.dart
flutter run --profile -d "$PHONE" -t lib/main_optimized.dart
```

| Comparison | Single change | Evidence to look for |
| --- | --- | --- |
| Baseline → lazy | Replace eager construction of 500 row widgets with the builder in `lib/solution/lazy_feed.dart`. | Less UI work creating offscreen rows. Eager creation does not imply painting all 500. |
| Lazy → precomputed | Compute immutable scores once in `initState`. | Fewer repeated calculations during scrolling. Check startup cost and retained data separately. |
| Precomputed → optimized | Restrict `ListenableBuilder` to the progress header. | Scrolling still creates newly visible rows, but progress updates no longer recreate the feed. |

For attribution, take a **separate** recording with widget build tracking
enabled, or use the CPU profiler to look for `scoreFor`. Extra tracing can
affect timing. If raster dominates, inspect paint and compositing events
before attributing delays to Dart. If results overlap, report that uncertainty.
Functional tests, emulators, debug sessions and Docker builds cannot establish
the phone's frame timings.
