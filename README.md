# audiohabtics

An Android-only Flutter plugin that turns audio from an existing player into vibrations.
The Dart API attaches Android's `HapticGenerator` to the player's audio session.

## Requirements

- Flutter 3.47 or later and Dart 3.13.7 or later within Dart 3.
- Android SDK 36 to build the plugin.
- Android 12 (API 31) or later and hardware that supports audio-coupled haptics. On older Android versions and unsupported devices, `isSupported()` and `enable()` return `false` for a valid session ID. Audio playback can continue.

## Add it to your app

Install the [pub.dev package](https://pub.dev/packages/audiohabtics) from your app's folder.

```sh
flutter pub add audiohabtics
```

To develop against a local checkout, use a `path` dependency pointing to that checkout instead.

## Use it with an audio player

1. Configure the Android player to allow haptic channels. The example calls `AudioAttributes.Builder.setHapticChannelsMuted(false)` before creating its `MediaPlayer`. The plugin declares `android.permission.VIBRATE` in its manifest so this setting can take effect.
2. Once the player has an audio session, get its positive session ID. For Java `MediaPlayer`, use `getAudioSessionId()`. Pass that same ID to Dart and enable the effect before starting playback.
3. Call `disable()` before releasing the player. If the player gets a new session ID, call `enable()` again with that ID.

```dart
import 'package:audiohabtics/audiohabtics.dart';

Future<bool> enableHaptics(int sessionId) async {
  if (!await Audiohabtics.isSupported()) return false;
  return Audiohabtics.enable(sessionId);
}

Future<void> disableHaptics() => Audiohabtics.disable();
```

## Dart and Java methods

Dart sends the calls through `MethodChannel('audiohabtics')` to `com.creadv.audiohabtics.AudiohabticsPlugin`.

| Dart method | Java behavior |
| --- | --- |
| `Future<bool> isSupported()` | Checks the Android version and calls `HapticGenerator.isAvailable()`. This checks device support. |
| `Future<bool> enable(int sessionId)` | Releases the previous effect, calls `HapticGenerator.create(sessionId)`, and calls `setEnabled(true)`. Returns `true` when Android accepts the effect and `false` if the effect is unavailable or Android rejects it. |
| `Future<void> disable()` | Calls `release()` on the active effect. Safe to call with no active effect. The plugin also releases the effect when the Flutter engine detaches. |

An ID outside the range `1` through `2147483647` throws a Dart `RangeError`. If an Android call throws, Dart receives a `PlatformException` with code `AUDIO_HAPTICS_ERROR`.

[Android HapticGenerator](https://developer.android.com/reference/android/media/audiofx/HapticGenerator) · [Android AudioAttributes.Builder](https://developer.android.com/reference/android/media/AudioAttributes.Builder#setHapticChannelsMuted(boolean))

## Run the example

From the plugin folder, connect an Android device and run these commands.

```sh
cd example
flutter run
```

Tap **Play beat** to play the bundled audio. On unsupported devices, the example plays the beat and shows that haptics are unavailable. Tap **Stop** to stop playback and release the effect. Use a compatible physical device to check that you can feel the vibration.

[Example Dart code](example/lib/main.dart) · [Example Java player](example/android/app/src/main/java/com/creadv/audiohabtics_example/MainActivity.java)
