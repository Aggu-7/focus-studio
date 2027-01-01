import 'package:flutter_test/flutter_test.dart';
import 'package:focus_frontend/main.dart';

void main() {
  testWidgets('Dashboard opens in demo mode', (tester) async {
    await tester.pumpWidget(const FocusApp());
    expect(find.text('Focus dashboard'), findsOneWidget);
    expect(find.text('Demo'), findsOneWidget);
  });
}
