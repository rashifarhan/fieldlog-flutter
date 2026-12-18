# Verification log

## GitHub Actions

[Run 50332456426](https://github.com/rashifarhan/fieldlog-flutter/actions/runs/50332456426) checked out commit `7a26260` on Ubuntu with Flutter 3.47.9. Dependency resolution, formatting, analysis and all 26 tests passed. `flutter build apk --debug` produced `build/app/outputs/flutter-apk/app-debug.apk`. The workflow checks compilation only for Android and does not launch an emulator.

The [first run](https://github.com/rashifarhan/fieldlog-flutter/actions/runs/50331787466) exposed a header overflow at 320 logical pixels and 200% text scaling. At large text sizes the sync button now uses an icon with an accessible label. The original test also checks that the control stays within the screen.

## Local checks

Checked with Flutter 3.47.9 stable and Dart 3.13.7 on macOS.

| Check | Result |
| --- | --- |
| Fresh local clone | `flutter pub get --offline` resolved from cache. `flutter analyze --no-pub` found no issues. |
| Formatting | `dart format --output=none --set-exit-if-changed lib test integration_test` passed. |
| 26 unit and widget cases | Passed using Flutter’s headless test engine directly with the host SQLite library. Standard `flutter test --no-pub` could not download SQLite. A temporary host SQLite configuration reached the runner, which could not bind to 127.0.0.1. The override was removed. |
| Integration scenario | Passed using a headless widget binding and a sample PNG. The checked-in device binding remains unverified. |
| Separate headless processes | After the saved confirmation, the first process exited without closing the database. A second process recovered the pending visit and sample photo. After a lost reply, automatic retry left one synced visit and one matching simulated server record. |
| One-command launch | `flutter run` reached device discovery. ADB could not open its local listener. |
| Android debug build | Gradle could not create its file-lock socket. The local build was blocked. The CI build passed. |
| iOS simulator build | CoreSimulator was unavailable and Xcode could not write its Swift package and module caches. No iOS build verified. |

The [walkthrough](../walkthrough/fieldlog-walkthrough.mp4) uses frames captured from the running Flutter widgets with synthetic shop data, an injected sample gallery image and a controlled retry clock. It closes and reopens the file-backed client database. The timing is edited. It has optional captions and no audio. It does not demonstrate an OS process kill or native camera UI.

The local MP4 decoded without errors. It contains 71.58 seconds of H.264 video and a subtitle track. All relative links in the README and verification and design notes resolve to tracked files.

## Automated coverage

- Keep the form open if a newer edit arrives during Keep draft. Ignore late retry schedules after pause or disposal.
- Reopen saved visits and drafts, keep photo bytes, suppress duplicate submissions and roll back interrupted promotion.
- Handle a lost response, a late response, a failed local receipt write, an invalid reply after an outage, rate limiting and permanent rejection.
- Coalesce overlapping triggers, recover a backlog larger than five visits and keep older work eligible at midnight.
- Preserve visible data after refresh failure, keep form values on save failure, handle unreadable drafts, check a 320-pixel layout at 200% text size and retry database startup.

## Remaining device checks

1. Run the README checks on a configured emulator or phone. Try airplane mode and restore service.
2. Force-stop after the saved confirmation, reopen, then repeat during an upload. Check that the original visit appears only once.
3. Cancel and deny camera access, import a gallery photo, background during selection and test Android activity recreation.
4. Check low disk space, timezone changes, extended suspension and an actual power cycle. SQLite transactions protect committed writes under normal conditions. No power-loss test was performed.
