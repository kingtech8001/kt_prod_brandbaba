// This is a basic Flutter widget test for Brand Baba.

import 'package:flutter_test/flutter_test.dart';
import 'package:brand_baba/main.dart';

void main() {
  testWidgets('Brand Baba app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
  });
}
