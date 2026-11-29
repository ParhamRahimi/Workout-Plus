# Workout Plus

An iPhone workout tracker built with SwiftUI and SwiftData. Log sets, follow a
plan rotation, view training history and progress, record body measurements,
and optionally sync with Apple Health. Includes a widget and Live Activities.

Requires iOS 26 or later. This release uses kilograms and centimetres.

## Build

1. Open `Workout Plus.xcodeproj` with Xcode 26 or later.
2. Select the **Workout Plus** scheme and an iPhone simulator, then run.
3. For a physical iPhone, copy the settings from `Config/Project.xcconfig` into
   an ignored `Config/Signing.local.xcconfig`. Set a development team, a unique
   bundle identifier, and an App Group registered for that team. Both app and
   widget use those settings.

Do not change identifiers for an already installed personal copy unless you
intend to create a separate app/container. Existing local signing overrides
can preserve its installation and stored data.

```xcconfig
WORKOUT_DEVELOPMENT_TEAM = YOUR_TEAM_ID
WORKOUT_BUNDLE_IDENTIFIER = com.example.workoutplus
WORKOUT_APP_GROUP = group.com.example.workoutplus
```

Free-account development builds may require periodic signing renewal. See
[SIGNING-RENEWAL.md](SIGNING-RENEWAL.md). Consumers should use a distributed build,
not a weekly development-signing workflow.

## Plans and sample JSON

Use **Workouts → Plans → Import** to import a JSON file or paste JSON.
Use **Create plan**, or swipe an existing plan to **Edit**, for in-app editing.
The file is a plan, not a training-history backup.

- [Minimal JSON example](Examples/minimal-plan.json): easiest starting point.
- [Three-day full-body plan](Examples/three-day-full-body.json): a sanitized
  example preserving the latest plan's exercise selection, set counts, rep
  ranges, and A/B/C rotation. No personal performances, dates, starting loads,
  symptoms, or equipment-history commentary are included.
- [Format guide](Docs/PLAN-FORMAT.md) and [JSON Schema](Examples/plan.schema.json).

The three-day example is also the fresh-install starter plan. It is an editable
example, not an individualized training prescription. Select appropriate loads,
reduce volume when necessary, and get instruction for unfamiliar movements.

## App behavior

Weight, rep, timed-set, bodyweight, and waist inputs use scroll wheels. A
first-use welcome screen and optional app authentication are available. There
is no inactive-window privacy cover. Widget/Live Activity details are opt-in.
Progression suggestions are text only: new log sheets use last session's values
without automatically increasing loads. JSON import and in-app plan editing
are both available.

Exercise images load automatically from supported public HTTPS hosts. The
100 MB image cache is included in device backups. Photos save at original JPEG
resolution. Clipboard exports retain normal Universal Clipboard behavior;
temporary export files are cleaned on closing Export and on app launch.

[Historical simulator screenshots](Docs/SCREENSHOTS.md) document earlier versions.

Training-data JSON backups exclude photos and optional profile/settings. Read
the [privacy policy](PRIVACY.md) and [support information](SUPPORT.md).

## Development and release

Run `bash Tools/run_checks.sh` for the focused data-safety checks and sample-plan
validation. CI builds app/widget Debug and Release with signing disabled.
Run `bash Tools/run_ui_checks.sh` after installing an iOS 26+ simulator runtime
to exercise scroll wheels, immediate workout return, rest timers, and JSON import on an isolated
simulator. It exports screenshots into ignored `TestResults/`.
[Release checklist](Docs/RELEASE-CHECKLIST.md) tracks what requires a signed
archive, physical devices, Apple account access, and beta feedback.

Original project material is licensed under the
[PolyForm Noncommercial License 1.0.0](LICENSE), with required attribution to
**Parham Rahimi** in [NOTICE](NOTICE). This is source-available software, not
OSI-approved open-source software. Noncommercial use, modification, and
redistribution are permitted under the license, including its explicit
organizational permissions. General commercial use, resale, and commercial
use of derivative versions are not granted by this license; contact the author
for separate permission. The actual license terms control this summary.

Keep the required notice and license terms with redistributed copies.
Exercise imagery has separate
[third-party provenance](THIRD-PARTY-NOTICES.md). See
[contribution guidance](CONTRIBUTING.md) and [security reporting](SECURITY.md).
