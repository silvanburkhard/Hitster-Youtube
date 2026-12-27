import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/main.dart';
import 'package:hitster_youtube/pages/offline_page.dart';
import 'package:hitster_youtube/services/app_settings.dart';
import 'package:hitster_youtube/services/connection_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Offline-Seite öffnet und schliesst sich selbst', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    addTearDown(() => isOffline.value = false);
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'CH')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const MainApp());
    expect(find.text('STARTE EIN SPIEL'), findsOneWidget);

    isOffline.value = true;
    await tester.pumpAndSettle();
    expect(find.byType(OfflinePage), findsOneWidget);

    // Die Zurück-Taste darf sie nicht schliessen
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(OfflinePage), findsOneWidget);

    isOffline.value = false;
    await tester.pumpAndSettle();
    expect(find.byType(OfflinePage), findsNothing);
    expect(find.text('STARTE EIN SPIEL'), findsOneWidget);
  });

  testWidgets('über dem Kartenstapel erscheint sie erst nach dem Schliessen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await AppSettings.load();
    addTearDown(() {
      isOffline.value = false;
      needsConnection.value = true;
    });
    await tester.pumpWidget(const MainApp());

    needsConnection.value = false;
    isOffline.value = true;
    await tester.pumpAndSettle();
    expect(find.byType(OfflinePage), findsNothing);

    needsConnection.value = true;
    await tester.pumpAndSettle();
    expect(find.byType(OfflinePage), findsOneWidget);
  });
}
