# Trump Developer Add-on

<p align="center">
  A satirical Flutter development add-on that occasionally brings a pixel-art
  cameo and a quote to the screen.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.0.0-FF9800?logo=dart&logoColor=white" alt="Version 1.0.0">
  <img src="https://img.shields.io/badge/Flutter-development%20add--on-02569B?logo=flutter" alt="Flutter development add-on">
  <img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license">
</p>

## Preview

| Light theme | Dark theme |
| --- | --- |
| <img src="https://github.com/arononak/trump/blob/main/screenshots/trump-light.png?raw=true" alt="Trump tip in light theme" width="320"> | <img src="https://github.com/arononak/trump/blob/main/screenshots/trump-dark.png?raw=true" alt="Trump tip in dark theme" width="320"> |

The overlay floats above the current route, types its quote like a chat message,
and disappears automatically. It uses the app locale for English or Polish
quotes and adapts its speech bubble to light and dark themes.

## Install

```yaml
dependencies:
  trump: ^1.0.0
```

## Quick start

Create one addon instance and attach it to the root navigator:

```dart
import 'package:flutter/material.dart';
import 'package:trump/trump.dart';

final trumpAddon = TrumpAddon(
  triggerMode: TrumpTriggerMode.randomInterval,
  minRandomIntervalSeconds: 10,
  maxRandomIntervalSeconds: 60,
);

MaterialApp(
  navigatorObservers: [trumpAddon],
  home: const HomePage(),
)
```

The addon is enabled by default in debug builds and disabled in release builds.
Set `enabled: false` to turn it off in debug; release builds remain protected
even if `enabled: true` is passed. Call `trumpAddon.dispose()` when the app
owning the instance is disposed.

## Configure

Choose timed appearances or device shaking:

```dart
trumpAddon.updateSettings(
  triggerMode: TrumpTriggerMode.shake,
);
```

For timed appearances, configure a random interval between 10 and 60 seconds.
`initialDelaySeconds` controls the first timed appearance, while shake mode
waits for a device shake. `showDurationSeconds` sets how long each tip stays
visible. The observer belongs on `MaterialApp`'s root navigator, so the overlay
remains visible above list and detail routes.

The package does not change your app's theme. The included example uses
Material 3 with an orange seed (`0xFFFF9800`) and demonstrates both light and
dark appearances.

## Example

Run the included Flutter app:

```sh
cd example
flutter pub get
flutter run
```

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for release history.
