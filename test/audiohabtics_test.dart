import 'package:audiohabtics/audiohabtics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('audiohabtics');

  test('passes the session ID and forwards all three calls', () async {
    final calls = <MethodCall>[];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return call.method == 'disable' ? null : true;
    });

    expect(await Audiohabtics.isSupported(), isTrue);
    expect(await Audiohabtics.enable(42), isTrue);
    await Audiohabtics.disable();

    expect(calls.map((call) => call.method), [
      'isSupported',
      'enable',
      'disable',
    ]);
    expect(calls[1].arguments, 42);
  });

  test('returns false when Android cannot provide haptics', () async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (_) async => false,
    );

    expect(await Audiohabtics.isSupported(), isFalse);
    expect(await Audiohabtics.enable(42), isFalse);
  });

  test('rejects invalid Android session IDs before calling Java', () async {
    await expectLater(Audiohabtics.enable(0), throwsRangeError);
    await expectLater(Audiohabtics.enable(0x80000000), throwsRangeError);
  });
}
