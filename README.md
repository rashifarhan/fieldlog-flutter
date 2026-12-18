# FieldLog

A Flutter app for recording shop visits when the signal comes and goes. The agent sees **Visit saved on this phone** after the local transaction commits. **Synced** appears only after the simulated service confirms the complete visit and the app saves the receipt.

[Watch the 72-second walkthrough](walkthrough/fieldlog-walkthrough.mp4) · [Verification](docs/verification.md) · [Design decisions](docs/decisions.md)

## Run

Use Flutter 3.47.9 stable (Dart 3.13.7) with a running Android emulator or iOS Simulator and its usual development tools. From the repository root, run

```sh
flutter run
```

With multiple targets, use `flutter devices` and `flutter run -d <device-id>`. The first build needs network access to fetch packages and platform dependencies. Generated Drift code and the lockfile are included. No account, API key or separate server is required.

## Try a lost reply

1. Open **Simulated sync** and select **Offline**. Leave a network interface enabled so the later simulated requests can run.
2. Tap **Log visit**. Enter a shop name, select an outcome, add a note and optionally choose a shopfront photo. Tap **Save visit**.
3. Close and reopen the app. The visit and photo should still appear. Offline simulation persists across launches.
4. Select **Accept but lose reply** and tap **Retry pending**. The simulated service records the visit but drops its first reply. FieldLog keeps the local copy pending.
5. Leave the app open. The next attempt reuses the visit ID and receives the original receipt. The badge changes to **Synced**.

The demo also includes a slow response, a one-off service failure, rate limiting, rejection and invalid replies. Switch back to **Normal** after trying a persistent scenario. A permanently rejected record stays visible under **Details**. Use sample data.

## How it works

- **Today’s visits** watches Drift for the current local day. A separate count includes unsynced visits from earlier days. A refresh error keeps the last loaded list visible.
- **Log visit** saves one draft after a 500 ms pause in typing. Keep or discard it on Back. An edit can be lost if the process dies before the draft write finishes. A completed visit and its optional photo commit together.
- **Sync** runs in the foreground on launch, save, resume, connection changes and scheduled retries. It sends one visit at a time. A separate local SQLite database simulates the service, so a simulated receipt is local to this installation. There is no cloud backup.
- **Validation** requires a shop name up to 120 characters, a note up to 2,000 and one of four outcomes. I chose Order placed, Follow-up needed, No order and Shop closed. A photo is optional and limited to 5 MB after picking.

## Checks

```sh
flutter analyze
flutter test
flutter test integration_test/visit_flow_test.dart -d <device-id>
```

Regenerate the database code after schema changes with `dart run build_runner build`. The [CI workflow](.github/workflows/ci.yml) checks formatting, analysis, tests and a debug Android build. See [what ran locally](docs/verification.md) for platform limitations.

## What I would change first

I would replace the simulator with an authenticated HTTPS service. It must persist the visit ID, payload fingerprint and receipt together so a lost response can be retried safely across devices and server restarts. I would then add OS-managed background work, encryption and retention rules, and a repair flow for rejected visits.

## Development

I used Codex to plan the work, implement the app, generate failure cases and review the results. [Build order](docs/implementation-plan.md) covers the main steps. Local coding and checks took roughly half an hour of active work in two sessions, excluding the pause between sessions, planning and publication. The device build and physical interruption checks remain open.
