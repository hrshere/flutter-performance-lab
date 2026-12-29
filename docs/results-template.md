# Scroll jank results

**Pending physical Android measurement by Himanshu.** Copy this sheet for
each device and revision. Follow the [lab protocol](labs/01-scroll-jank.md).

- Date, operator and Git commit
- Phone model, Android version and OS build
- Flutter, Dart and engine versions from `flutter --version`
- Actual refresh rate (Hz), adaptive setting and budget (1000 / Hz in ms)
- Orientation, text scale, battery mode, thermal conditions
- Profile mode, 500 trails, 10 s warm-up, return to top, ten drags over 10 s
- Run order, deviations and discarded traces with reasons

## Raw observations

Use one row per recording. Enter UI and raster **p95 / max** in milliseconds
separately. For p95 sort each duration series ascending and take the value
at one-based rank ceil(0.95 × frame count). Count each frame over budget on
either stage once. Jank percentage = 100 × janky frames / total frames.
Link the timeline export and a selected-frame screenshot for every row.

| Stage | Round | Last trail / % | Frames | UI ms | Raster ms | Janky | Jank % | Evidence / frame ID |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Baseline | 1 | | | | | | | |
| Baseline | 2 | | | | | | | |
| Baseline | 3 | | | | | | | |
| Lazy | 1 | | | | | | | |
| Lazy | 2 | | | | | | | |
| Lazy | 3 | | | | | | | |
| Precomputed | 1 | | | | | | | |
| Precomputed | 2 | | | | | | | |
| Precomputed | 3 | | | | | | | |
| Optimized | 1 | | | | | | | |
| Optimized | 2 | | | | | | | |
| Optimized | 3 | | | | | | | |

## Interpretation

Report median per-run values before → after and note the range across rounds.

| Change | UI p95 ms | Raster p95 ms | Janky count / rate | Before and after timeline events |
| --- | --- | --- | --- | --- |
| Baseline → lazy | | | | |
| Lazy → precomputed | | | | |
| Precomputed → optimized | | | | |
| Baseline → optimized | | | | |

- Which stage exceeded the budget? Which events support the diagnosis?
- Did the outcome exceed run-to-run variation? What could confound it?
- What startup or memory costs did you check separately?
- Which single change would you try next?
