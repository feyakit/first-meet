import 'package:xiaoman_bump/core/services/sync_service.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaoman_bump/core/models/models.dart';
import 'package:xiaoman_bump/core/services/app_state.dart';

void main() {
  test('new households do not share a default code', () {
    final code = PregnancyConfig.initial().inviteCode;
    expect(code, hasLength(36));
    expect(code, isNot(PregnancyConfig.initial().inviteCode));
  });
  test('clipboard backup omits credentials', () async {
    SharedPreferences.setMockInitialValues({});
    final app = BumpAppNotifier();
    await Future<void>.delayed(Duration.zero);
    final config = jsonDecode(app.exportAllAsJson())['config'] as Map;
    for (final name in ['inviteCode', 'aiApiKey', 'supabaseAnonKey']) {
      expect(config.containsKey(name), isFalse, reason: name);
    }
    app.dispose();
  });
  test(
      'revision is persistent and isolated by household; restore reverts cursor',
      () async {
    SharedPreferences.setMockInitialValues({});
    final fake = FakeCloud();
    var app = BumpAppNotifier(sync: fake);
    await Future<void>.delayed(Duration.zero);
    expect(await app.pushToCloud(), isNull);
    expect(fake.expected, 0);
    app.dispose();
    app = BumpAppNotifier(sync: fake);
    await Future<void>.delayed(Duration.zero);
    expect(await app.pushToCloud(), isNull);
    expect(fake.expected, 1);
    await app.addDiaryEntry(content: 'local');
    expect(await app.pullFromCloud(), isNull);
    expect(app.toSyncPayload()['diaryEntries'], isEmpty);
    expect(await app.undoPull(), isNull);
    expect(app.toSyncPayload()['diaryEntries'], hasLength(1));
    await app.updateConfig(PregnancyConfig.initial());
    await app.pushToCloud();
    expect(fake.expected, 0);
    app.dispose();
  });
}

class FakeCloud implements FamilySyncService {
  int expected = -1;
  late Map<String, dynamic> data;
  @override
  Future<int> push(PregnancyConfig config, Map<String, dynamic> payload,
      int revision) async {
    data = payload;
    expected = revision;
    return revision + 1;
  }

  @override
  Future<(int, Map<String, dynamic>)> pull(PregnancyConfig config) async =>
      (3, Map.fromEntries(data.entries.toList().reversed));
}
