import 'package:flutter_test/flutter_test.dart';

import 'package:agro_acopio/app/app.dart';

void main() {
  testWidgets('la aplicación base muestra el nombre AgroAcopio', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AgroAcopioApp());

    expect(find.text('AgroAcopio'), findsOneWidget);
  });
}
