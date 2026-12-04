import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_portal/common/widget/loader.dart';

void main() {
  testWidgets('muestra un indicador de carga', (final WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Loader()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
