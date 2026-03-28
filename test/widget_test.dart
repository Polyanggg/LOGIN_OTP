import 'package:flutter_test/flutter_test.dart';

import 'package:login_otp/main.dart';

void main() {
  testWidgets('Welcome page shows title and sign in', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Continue to sign in'), findsOneWidget);
  });
}
