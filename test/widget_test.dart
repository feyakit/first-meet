import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaoman_bump/app.dart';

void main() {
  testWidgets('XiaoManApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: XiaoManApp()));
    await tester.pump();
    expect(find.byType(XiaoManApp), findsOneWidget);
  });
}
