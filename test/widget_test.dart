import 'package:flutter_test/flutter_test.dart';
import 'package:password_monster/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PasswordMonsterApp());
    await tester.pump();
  });
}
