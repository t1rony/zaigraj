import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';

void main() {
  testWidgets('Aplikacija se zažene na zaslonu za prijavo', (WidgetTester tester) async {
    await tester.pumpWidget(const ZaigrajApp());
    await tester.pumpAndSettle();

    // Naslov v AppBar-u in gumb za prijavo.
    expect(find.widgetWithText(AppBar, 'Prijava'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Prijava'), findsOneWidget);
    expect(find.text('Ustvari račun'), findsOneWidget);
  });
}
