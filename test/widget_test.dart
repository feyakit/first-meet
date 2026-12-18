import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_meet/app.dart';

void main() {
  testWidgets('FirstMeetApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FirstMeetApp()));
    await tester.pump();
    expect(find.byType(FirstMeetApp), findsOneWidget);
  });
}
