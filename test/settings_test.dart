import 'package:xiaoman_bump/core/services/app_state.dart';
import 'memory_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaoman_bump/features/settings/settings_screen.dart';

void main() {
  testWidgets('compact settings confirms before replacing local records',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(
        overrides: [storeProvider.overrideWithValue(MemoryStore())],
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pumpAndSettle();
    final pull = find.text('拉取数据');
    await tester.ensureVisible(pull);
    await tester.pumpAndSettle();
    await tester.tap(pull);
    await tester.pumpAndSettle();
    expect(find.text('替换本机记录？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('替换本机记录？'), findsNothing);
  });
}
