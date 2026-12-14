# audiohabtics example

Connect an Android device, then run `flutter run` from this folder. Tap **Play beat** to play the bundled audio and **Stop** to release the audio player and haptic effect.

The Java player gives Dart its audio session ID. Dart passes that ID to the plugin before playback starts. On unsupported devices, the example still plays audio. Use a compatible physical device running Android 12 or later to test the vibration.

See the [plugin readme](../README.md) for setup and API details.
