import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestion_locative/main.dart';

void main() {
  testWidgets('App boots and shows the Phase 0 placeholder screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: GestionLocativeApp()));
    await tester.pumpAndSettle();

    expect(find.text('Gestion Locative'), findsOneWidget);
  });
}
