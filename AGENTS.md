# Working agreements

Use Flutter 3.32.8 with Dart 3.8.1. Start from a clean main, create a branch
per change and use separate worktrees for parallel edits. Check git status
before staging named files. Keep build products, traces, SDKs and keys out of Git.

| Owner | Responsibility |
| --- | --- |
| Architecture | Approve stage boundaries and shared feed contracts before edits |
| Development | lib/ and Android host, shared accessible presentation |
| QA | test/ and functional parity through each main function |
| DevOps | Dockerfile and CI, pinned toolchain and profile outputs |
| Documentation | README and docs/, scenario and blank evidence forms |
| Review | Independently inspect diffs, controls and reproducibility |

Keep the exercise deliberately expensive. Each subsequent target changes a
single variable. Keep scoring deterministic and offline. Prefer SDK APIs.
Use the commands below from the root before handoff.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --profile -t lib/main.dart
flutter build apk --profile -t lib/main_optimized.dart
```

Report failures and skipped checks. Only physical Android profile traces
support performance findings. Never publish or change visibility implicitly.
