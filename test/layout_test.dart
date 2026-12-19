import 'package:xiaoman_bump/core/services/app_state.dart';
import 'memory_store.dart';
import 'dart:convert';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaoman_bump/app.dart';
import 'package:xiaoman_bump/core/models/models.dart';

Future<String> openApp(WidgetTester tester, {double width = 320}) async {
  tester.view.physicalSize = Size(width, 568);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final config = PregnancyConfig.initial().copyWith(
    isInitialized: true,
    nickname: '小满妈妈',
  );
  SharedPreferences.setMockInitialValues({
    'xiaoman_bump_app_state_v1': jsonEncode({'config': config.toJson()}),
  });
  await tester.pumpWidget(ProviderScope(
      overrides: [storeProvider.overrideWithValue(MemoryStore())],
      child: const XiaoManApp()));
  await tester.pumpAndSettle();
  return config.inviteCode;
}

void main() {
  testWidgets('medicine entry, save, take, undo and inventory on 320px',
      (tester) async {
    await openApp(tester);
    await tester.ensureVisible(find.text('用药提醒'));
    await tester.tap(find.text('用药提醒'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('添加计划'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '示例');
    await tester.enterText(find.byType(TextFormField).at(1), '一次');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('已服'));
    await tester.tap(find.text('已服'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认'));
    await tester.pumpAndSettle();
    expect(find.text('撤销'), findsOneWidget);
    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('已服'), const Offset(0, 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('药箱'));
    await tester.pumpAndSettle();
    expect(find.text('补库存'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('home offers settings without exposing invitation details',
      (tester) async {
    final code = await openApp(tester);
    expect(find.textContaining(code), findsNothing);
    expect(find.text('设置').hitTestable(), findsOneWidget);
  });

  testWidgets('compact dashboard keeps shortcuts and health records readable',
      (tester) async {
    await openApp(tester);
    await tester.ensureVisible(find.text('数胎动'));
    await tester.pumpAndSettle();
    expect(find.text('数胎动'), findsOneWidget);
    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('健康记录'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('记录'), findsOneWidget);
    expect(
        tester
            .getSemantics(find.text('记录'))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        Tristate.isTrue);
  });
}
