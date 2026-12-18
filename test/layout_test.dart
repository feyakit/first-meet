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
  await tester.pumpWidget(const ProviderScope(child: XiaoManApp()));
  await tester.pumpAndSettle();
  return config.inviteCode;
}

void main() {
  testWidgets('home offers settings without exposing invitation details',
      (tester) async {
    final code = await openApp(tester);
    expect(find.textContaining(code), findsNothing);
    expect(find.text('设置').hitTestable(), findsOneWidget);
  });

  testWidgets('compact dashboard keeps shortcuts and health records readable',
      (tester) async {
    await openApp(tester);
    final shortcuts = tester.getBottomLeft(find.text('数胎动')).dy;
    final nav = tester.getTopLeft(find.text('记录')).dy;
    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('健康记录'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(shortcuts, lessThan(nav - 32));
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
