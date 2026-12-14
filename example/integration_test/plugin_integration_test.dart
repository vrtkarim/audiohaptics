import 'package:audiohabtics/audiohabtics.dart';
import 'package:audiohabtics_example/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plays and stops a beat through the Android channels', (
    tester,
  ) async {
    await Audiohabtics.isSupported();
    await Audiohabtics.disable();

    app.main();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play beat'));
    await tester.pumpAndSettle();
    expect(find.text('Stop'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Playback stopped.'), findsOneWidget);
  });
}
