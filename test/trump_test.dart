import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:trump/trump.dart';

void main() {
  test('provides 20 quotes in Polish and English', () {
    expect(trumpQuotes, hasLength(20));
    for (final quote in trumpQuotes) {
      expect(quote.forLocale(const Locale('pl')), isNotEmpty);
      expect(quote.forLocale(const Locale('en')), isNotEmpty);
    }
  });

  test('uses English for unsupported locales', () {
    expect(
      trumpQuotes.first.forLocale(const Locale('de')),
      trumpQuotes.first.english,
    );
  });

  testWidgets('shows an overlay after the initial delay and hides it', (
    tester,
  ) async {
    final addon = TrumpAddon(initialDelaySeconds: 1, showDurationSeconds: 2);
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [addon],
        home: const Scaffold(body: Text('Example')),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('TRUMP SAYS'), findsOneWidget);
    final cardPosition = tester.widget<Positioned>(
      find.byKey(const ValueKey('trump-speech-card-position')),
    );
    expect(cardPosition.left, inInclusiveRange(0, 800));
    expect(cardPosition.top, inInclusiveRange(0, 600));

    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Details')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('TRUMP SAYS'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('TRUMP SAYS'), findsNothing);
    addon.dispose();
  });

  testWidgets('shake mode waits for a shake instead of the initial timer', (
    tester,
  ) async {
    final originalPlatform = SensorsPlatform.instance;
    final sensorsPlatform = _FakeSensorsPlatform();
    SensorsPlatform.instance = sensorsPlatform;
    addTearDown(() => SensorsPlatform.instance = originalPlatform);

    final addon = TrumpAddon(
      triggerMode: TrumpTriggerMode.shake,
      initialDelaySeconds: 0,
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [addon],
        home: const Scaffold(body: Text('Example')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(sensorsPlatform.accelerometerStreamRequested, isTrue);
    expect(find.text('TRUMP SAYS'), findsNothing);
    addon.dispose();
  });

  testWidgets('keeps the tip readable against a dark app theme', (
    tester,
  ) async {
    final addon = TrumpAddon(initialDelaySeconds: 1, showDurationSeconds: 2);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        navigatorObservers: [addon],
        home: const Scaffold(body: Text('Example')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    final surface = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('trump-tip-surface')),
    );
    final decoration = surface.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFF202938));
    expect(find.text('TRUMP SAYS'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    addon.dispose();
  });

  testWidgets('does not display the developer overlay when disabled', (
    tester,
  ) async {
    final addon = TrumpAddon(enabled: false, initialDelaySeconds: 0);
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [addon],
        home: const Scaffold(body: Text('Example')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('TRUMP SAYS'), findsNothing);
    addon.dispose();
  });
}

class _FakeSensorsPlatform extends SensorsPlatform {
  bool accelerometerStreamRequested = false;

  @override
  Stream<AccelerometerEvent> accelerometerEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) {
    accelerometerStreamRequested = true;
    return const Stream<AccelerometerEvent>.empty();
  }
}
