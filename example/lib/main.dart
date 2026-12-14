import 'package:audiohabtics/audiohabtics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: Demo()));

class Demo extends StatefulWidget {
  const Demo({super.key});

  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  static const _channel = MethodChannel('audiohabtics/demo');
  bool playing = false;
  bool busy = false;
  String message = 'Play the beat to try audio haptics.';

  Future<void> play() async {
    final id = (await _channel.invokeMethod<int>('loadAudio'))!;
    final enabled =
        await Audiohabtics.isSupported() && await Audiohabtics.enable(id);
    await _channel.invokeMethod<void>('playAudio');
    playing = true;
    message = enabled
        ? 'Audio haptics enabled.'
        : 'Playing audio. Haptics unavailable.';
  }

  Future<void> stop() async {
    try {
      await Audiohabtics.disable();
    } finally {
      await _channel.invokeMethod<void>('stopAudio');
      playing = false;
    }
  }

  Future<void> toggle() async {
    setState(() => busy = true);
    try {
      if (playing) {
        await stop();
        message = 'Playback stopped.';
      } else {
        await play();
      }
    } on PlatformException catch (e) {
      try {
        await stop();
      } on PlatformException {
        // keep the playback error.
      }
      message = e.message ?? e.code;
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio haptics')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : toggle,
              child: Text(playing ? 'Stop' : 'Play beat'),
            ),
          ],
        ),
      ),
    );
  }
}
