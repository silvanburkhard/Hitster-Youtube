import 'package:flutter_test/flutter_test.dart';
import 'package:hitster_youtube/main.dart';
import 'package:hitster_youtube/pages/offline_page.dart';
import 'package:hitster_youtube/services/connection_status.dart';

void main() {
  testWidgets('Offline-Seite öffnet und schliesst sich selbst', (tester) async {
    addTearDown(() => isOffline.value = false);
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
}
