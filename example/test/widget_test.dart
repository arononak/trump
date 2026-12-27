import 'package:example/main.dart';
import 'package:example/screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trump/trump.dart';

void main() {
  testWidgets('home only exposes the title, theme toggle, and next screen', (
    tester,
  ) async {
    await tester.pumpWidget(const TrumpExampleApp());
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(find.text('EXAMPLE APP'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.byType(RangeSlider), findsNothing);
    expect(find.text('On a timer'), findsNothing);
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(
      app.theme!.colorScheme.primary,
      ColorScheme.fromSeed(seedColor: const Color(0xFFFF9800)).primary,
    );
    expect(app.navigatorObservers!.single, isA<TrumpAddon>());
    expect(find.byTooltip('Use dark theme'), findsOneWidget);

    await tester.tap(find.byTooltip('Use dark theme'));
    await tester.pump();
    expect(find.byTooltip('Use light theme'), findsOneWidget);
    final darkApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(darkApp.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(TrumpQuotesScreen), findsOneWidget);
  });

  testWidgets('quote list opens quote details', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        supportedLocales: [Locale('pl'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: TrumpQuotesScreen(),
      ),
    );

    await tester.scrollUntilVisible(
      find.text(trumpQuotes.first.polish),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();

    expect(find.byType(TrumpQuoteDetailsPage), findsOneWidget);
    expect(find.text('Quote 1'), findsOneWidget);
    expect(find.text(trumpQuotes.first.polish), findsWidgets);
  });
}
