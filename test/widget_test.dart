import 'package:flutter_test/flutter_test.dart';
import 'package:rota_garaji/main.dart';

void main() {
  testWidgets('Rota Garaji ana ekrani acilir', (tester) async {
    await tester.pumpWidget(const RotaGarajiApp());

    expect(find.text('Rota Garaji'), findsOneWidget);
    expect(find.text('Yeni rota olustur'), findsOneWidget);
    expect(find.text('Istanbul'), findsWidgets);
  });
}
