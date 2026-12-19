import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:xiaoman_bump/core/services/app_state.dart';
import 'package:xiaoman_bump/core/services/journal_store.dart';
import 'package:xiaoman_bump/core/services/backup_service.dart';
import 'package:xiaoman_bump/core/services/timing.dart';
import 'package:xiaoman_bump/core/models/models.dart';
import 'package:xiaoman_bump/features/memory_book/memory_book_screen.dart';
import 'memory_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  test('3.x clipboard imports dates without local file references', () {
    final config = PregnancyConfig.initial().toJson();
    final data = BackupService.legacy(jsonEncode({
      'exportedAt': DateTime.now().toIso8601String(),
      'config': config,
      'kickSessions': [],
      'healthMetrics': [],
      'contractionLogs': [],
      'checklist': [],
      'diaryEntries': [
        {
          'imagePaths': ['old-photo']
        }
      ],
      'checkups': [
        {
          'reportImagePaths': ['old-report']
        }
      ],
      'medicine': {'plans': []},
    }));
    expect(data['dueDate'], config['dueDate']);
    expect(data['checkups'][0]['reportImagePaths'], isEmpty);
    expect(data['diaryEntries'][0]['imagePaths'], isEmpty);
    expect(data.containsKey('medicine'), isFalse);
    expect(() => BackupService.legacy('bad'), throwsFormatException);
  });
  final now = DateTime(2026, 8, 10, 12);
  List<ContractionLog> series(int n, {int interval = 300, int duration = 60}) =>
      List.generate(n, (i) {
        final start = now.subtract(Duration(seconds: i * interval + duration));
        return ContractionLog(
            id: '$i',
            startTime: start,
            endTime: start.add(Duration(seconds: duration)),
            durationSec: duration);
      });
  test(
      '511 requires hour of matching starts, checks every gap, duration and freshness',
      () {
    expect(matches511(series(4), now), isFalse);
    expect(matches511(series(13).reversed, now), isTrue);
    expect(matches511(series(13, interval: 301), now), isFalse);
    expect(matches511(series(13, duration: 59), now), isFalse);
    expect(matches511(series(13), now.add(const Duration(hours: 1))), isFalse);
    expect(matches511(series(15)..removeAt(5), now), isFalse);
  });
  test('five minute kick boundary', () {
    expect(
        effectiveKicks(
            [0, 299, 300, 599, 600].map((n) => now.add(Duration(seconds: n)))),
        3);
    expect(effectiveKicks([]), 0);
  });
  test(
      'migrates legacy once, verifies encrypted rows, serializes rapid writes and recovers previous state',
      () async {
    final cfg = PregnancyConfig.initial()
        .copyWith(aiApiKey: 'example-private-key', isInitialized: true);
    final key = await AesGcm.with256bits().newSecretKey();
    SharedPreferences.setMockInitialValues({
      JournalStore.legacy: jsonEncode({'config': cfg.toJson()})
    });
    final dir = await Directory.systemTemp.createTemp('xiaoman');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/journal.db';
    final store =
        JournalStore(driver: databaseFactoryFfi, path: path, testKey: key);
    addTearDown(store.close);
    final app = BumpAppNotifier(store: store);
    addTearDown(app.dispose);
    await app.ready;
    expect(app.state.loaded, isTrue);
    expect(
        (await SharedPreferences.getInstance())
            .containsKey(JournalStore.legacy),
        isFalse);
    await Future.wait(
        [for (int i = 0; i < 5; i++) app.addDiaryEntry(content: 'test-$i')]);
    expect(jsonDecode((await store.read())!)['diaryEntries'], hasLength(5));
    expect(jsonDecode((await store.read(previous: true))!)['diaryEntries'],
        hasLength(4));
    expect(latin1.decode(await File(path).readAsBytes()),
        isNot(contains(cfg.aiApiKey)));
    final db = await databaseFactoryFfi.openDatabase(path);
    expect(await db.query('journal'), hasLength(3));
    await db.execute(
        "UPDATE journal SET body=x'0001' WHERE seq=(SELECT max(seq) FROM journal)");
    await app.load();
    expect(app.state.loadFailed, isTrue);
    await app.load(previous: true);
    expect(app.state.diaryEntries, hasLength(4));
  });
  test('malformed old data stays untouched', () async {
    SharedPreferences.setMockInitialValues({JournalStore.legacy: '{broken'});
    final app = BumpAppNotifier(store: MemoryStore());
    await app.ready;
    expect(app.state.loadFailed, isTrue);
    expect(
        (await SharedPreferences.getInstance()).getString(JournalStore.legacy),
        '{broken');
    app.dispose();
  });
  test(
      'password backup restores original image and full diary without replacing secrets',
      () async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('backup');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => dir.path);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await dir.delete(recursive: true);
    });
    final app = BumpAppNotifier(store: MemoryStore());
    addTearDown(app.dispose);
    await app.ready;
    final pic = img.encodePng(img.Image(width: 12, height: 4));
    final file = await File('${dir.path}/photo.png').writeAsBytes(pic);
    await app
        .completeOnboarding(app.state.config.copyWith(aiApiKey: 'old-key'));
    for (int i = 0; i < 22; i++) {
      await app.addDiaryEntry(content: 'note-$i-end', imagePaths: [file.path]);
    }
    expect(MemoryBookScreen.buildMarkdown(app.state), contains('note-0-end'));
    final raw = app.backupData();
    expect(jsonEncode(raw), isNot(contains('old-key')));
    const password = 'tide-example-pass';
    final bytes = await BackupService.create(raw, password);
    await file.delete();
    await app.updateConfig(app.state.config.copyWith(aiApiKey: 'new-key'));
    await app.addDiaryEntry(content: 'after');
    await expectLater(
        BackupService.read(bytes, 'another-password'), throwsA(anything));
    expect(app.state.diaryEntries, hasLength(23));
    final snapshot = await BackupService.read(bytes, password);
    expect(await app.restore(snapshot, app.state), isNull);
    expect(app.state.diaryEntries, hasLength(22));
    expect(app.state.config.aiApiKey, 'new-key');
    expect(
        await File(app.state.diaryEntries.first.imagePaths.single)
            .readAsBytes(),
        pic);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
