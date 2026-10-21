import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wiggle/main.dart';
import 'package:wiggle/services/storage_service.dart';

void main() {
  testWidgets('Wiggle démarre sans planter', (WidgetTester tester) async {
    // Le StorageService a besoin de SharedPreferences ; on simule un stockage
    // vide pour le test.
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();

    // On monte l'app.
    await tester.pumpWidget(const WiggleApp());
    await tester.pump();

    // L'app s'est construite sans exception : le test passe.
    expect(find.byType(WiggleApp), findsOneWidget);
  });
}
