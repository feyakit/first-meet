import 'memory_store.dart';
import 'package:xiaoman_bump/core/services/sync_service.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaoman_bump/core/models/models.dart';
import 'package:xiaoman_bump/core/services/app_state.dart';

void main() {
  test('merge keeps independent edits and blocks edit/delete', () async {
    SharedPreferences.setMockInitialValues({});
    final cloud = FakeCloud();
    final a = BumpAppNotifier(store: MemoryStore(), sync: cloud);
    addTearDown(a.dispose);
    await a.ready;
    await a.addDiaryEntry(content: 'base');
    expect(await a.pushToCloud(), isNull);
    await a.addDiaryEntry(content: 'local');
    final rows = cloud.data['diaryEntries'] as List;
    rows[0] = <String, dynamic>{...rows[0], 'content': 'remote'};
    expect(await a.pullFromCloud(merge: true), isNull);
    expect(a.state.diaryEntries.map((e) => e.content),
        containsAll(['local', 'remote']));
    expect(await a.pushToCloud(), isNull);
    final e = a.state.diaryEntries.first;
    await a.deleteDiaryEntry(e.id);
    cloud.data['diaryEntries'][0] = <String, dynamic>{
      ...cloud.data['diaryEntries'][0],
      'content': 'double'
    };
    expect(await a.pullFromCloud(merge: true), contains('停止合并'));
    expect(a.state.diaryEntries, hasLength(1));
  });
  test('new households do not share a default code', () {
    final code = PregnancyConfig.initial().inviteCode;
    expect(code, hasLength(36));
    expect(code, isNot(PregnancyConfig.initial().inviteCode));
  });
  test('clipboard backup omits credentials', () async {
    SharedPreferences.setMockInitialValues({});
    final app = BumpAppNotifier(store: MemoryStore());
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
    var app = BumpAppNotifier(store: MemoryStore(), sync: fake);
    await Future<void>.delayed(Duration.zero);
    expect(await app.pushToCloud(), isNull);
    expect(fake.expected, 0);
    app.dispose();
    app = BumpAppNotifier(store: MemoryStore(), sync: fake);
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
    data = jsonDecode(jsonEncode(payload));
    expected = revision;
    return revision + 1;
  }

  @override
  Future<(int, Map<String, dynamic>)> pull(PregnancyConfig config) async =>
      (3, Map.fromEntries(data.entries.toList().reversed));
}
