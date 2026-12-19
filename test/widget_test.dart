import 'package:xiaoman_bump/core/services/app_state.dart';
import 'memory_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiaoman_bump/app.dart';

void main() {
  testWidgets('XiaoManApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [storeProvider.overrideWithValue(MemoryStore())],
        child: const XiaoManApp()));
    await tester.pump();
    expect(find.byType(XiaoManApp), findsOneWidget);
  });
}
