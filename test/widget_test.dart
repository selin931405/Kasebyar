import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasebyar/main.dart';

void main() {
  testWidgets('Kasebyar app opens with the dashboard', (tester) async {
    await tester.pumpWidget(const KasebyarApp());

    expect(find.text('کاسب‌یار'), findsOneWidget);
    expect(find.text('نمای کلی کسب‌وکار'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
