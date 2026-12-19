import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiaoman_bump/core/services/app_state.dart';
import 'package:xiaoman_bump/features/medicine/medicine.dart';
import 'memory_store.dart';

void main() {
  final monday = DateTime(2026, 1, 5);
  final med = Medicine(
      id: 'a',
      name: 'example',
      dose: 'test',
      start: monday,
      stock: 3,
      times: const [480, 1200],
      followUp: true);
  final b = PillBox(plans: [med]);
  final at = monday.add(const Duration(hours: 8));
  test('follow-up after midnight is retained when reopening the app', () {
    final late = Medicine(
        id: 'late',
        name: 'test',
        dose: 'example',
        start: monday,
        end: monday,
        times: const [1435],
        followUp: true);
    final pb = PillBox(plans: [late]);
    expect(pb.notifications(DateTime(2026, 1, 6, 0, 1)),
        [DateTime(2026, 1, 6, 0, 10)]);
    expect(pb.notifications(DateTime(2026, 1, 6, 0, 11)), isEmpty);
  });
  test('weekday, inclusive end and interval scheduling respect calendar days',
      () {
    final p = Medicine(
        id: 'b',
        name: 'B',
        dose: 'test',
        times: const [480],
        start: monday,
        days: const [1, 3],
        end: DateTime(2026, 1, 7));
    expect(p.activeOn(monday), isTrue);
    expect(p.activeOn(DateTime(2026, 1, 6)), isFalse);
    expect(p.activeOn(DateTime(2026, 1, 7)), isTrue);
    expect(p.activeOn(DateTime(2026, 1, 12)), isFalse);
    final q = Medicine.fromJson({...med.toJson(), 'interval': 2});
    expect(q.activeOn(DateTime(2026, 1, 6)), isFalse);
    expect(q.activeOn(DateTime(2026, 1, 7)), isTrue);
    expect(q.activeOn(DateTime(2026, 1, 3)), isFalse);
    expect(q.change(enabled: false).activeOn(monday), isFalse);
  });
  test('snooze and follow up leave later scheduled dose untouched', () {
    final original = b.on(monday).first;
    final delayed = b.record(original, DoseState.delayed, at, delay: 30);
    final pending = delayed.notifications(at);
    expect(pending, hasLength(60));
    expect(pending.take(3), [
      at.add(const Duration(minutes: 30)),
      at.add(const Duration(minutes: 45)),
      monday.add(const Duration(hours: 20))
    ]);
    final done = delayed.record(original, DoseState.taken, at);
    expect(done.notifications(at).first, monday.add(const Duration(hours: 20)));
    expect(done.plans.first.stock, 2);
    expect(done.record(original, DoseState.taken, at).plans.first.stock, 2);
    expect(done.record(original, null, at).plans.first.stock, 3);
    final skipped = b.record(original, DoseState.skipped, at);
    expect(skipped.plans.first.stock, 3);
    expect(skipped.remove('a').logs, hasLength(1));
    expect(skipped.remove('a').notifications(at), isEmpty);
  });
  test(
      'a delayed dose crossing midnight stays visible; inventory never goes negative',
      () {
    final empty = b.put(med.change(stock: 0));
    final now = DateTime(2026, 1, 5, 23, 58);
    final delayed =
        empty.record(empty.on(now).last, DoseState.delayed, now, delay: 10);
    final next = delayed.on(DateTime(2026, 1, 6));
    expect(next, hasLength(3));
    final taken = delayed.record(next.first, DoseState.taken, now);
    expect(taken.plans.first.stock, 0);
    expect(taken.record(next.first, null, now).plans.first.stock, 0);
  });
  test(
      'persists only on device and in password backup; never shares with family or clipboard',
      () async {
    SharedPreferences.setMockInitialValues({});
    final app = BumpAppNotifier(store: MemoryStore());
    await app.ready;
    await app.changeMedicine(b.record(b.on(monday).first, DoseState.taken, at));
    final data = app.backupData();
    expect(data['medicine']['plans'], hasLength(1));
    expect(app.toSyncPayload().containsKey('medicine'), isFalse);
    expect(jsonDecode(app.exportAllAsJson())['medicine'], isNull);
    await app.load();
    expect(app.state.medicine.logs.values.first.status, DoseState.taken);
    await app.changeMedicine(const PillBox());
    expect(await app.restore(data, app.state), isNull);
    expect(app.state.medicine.plans.single.stock, 2);
    app.dispose();
  });
}
