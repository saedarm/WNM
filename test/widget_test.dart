import 'package:flutter_test/flutter_test.dart';

import 'package:wings_near_me/main.dart';

void main() {
  testWidgets('WingsNearMeApp smoke test', (WidgetTester tester) async {
    // Build our app.
    await tester.pumpWidget(const WingsNearMeApp());
  });
}
