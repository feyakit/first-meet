import 'dart:convert';
import 'sync_service.dart';

/// Compare normalized snapshots in the device's namespace (including media
/// paths). Never silently choose one side of an edit/edit or edit/delete.
Map<String, dynamic> mergeFamily(Map<String, dynamic> base,
    Map<String, dynamic> local, Map<String, dynamic> remote) {
  dynamic choose(dynamic original, dynamic a, dynamic b, String label) {
    final x = jsonEncode(a), y = jsonEncode(b), z = jsonEncode(original);
    if (x == y || y == z) return a;
    if (x == z) return b;
    throw SyncFailure('双方都修改了$label，已停止合并，请先备份并核对。');
  }

  Map<String, dynamic> index(List rows) {
    final map = <String, dynamic>{for (final r in rows) r['id'] as String: r};
    if (map.length != rows.length) throw const SyncFailure('记录编号重复，已停止合并');
    return map;
  }

  const groups = {
    'kickSessions': '胎动',
    'contractionLogs': '宫缩',
    'healthMetrics': '体征',
    'checkups': '产检',
    'checklist': '待产清单',
    'diaryEntries': '日记'
  };
  final result = <String, dynamic>{};
  for (final k in local.keys) {
    if (!groups.containsKey(k)) {
      result[k] = choose(base[k], local[k], remote[k], '孕期档案');
      continue;
    }
    final old = index(base[k]), a = index(local[k]), b = index(remote[k]);
    final merged = <dynamic>[];
    for (final id in {...a.keys, ...b.keys}) {
      final value = choose(old[id], a[id], b[id], '同一条${groups[k]}记录');
      if (value != null) merged.add(value);
    }
    final stamp = {
      'kickSessions': 'startTime',
      'contractionLogs': 'startTime',
      'healthMetrics': 'recordedAt',
      'diaryEntries': 'createdAt'
    }[k];
    if (stamp != null) {
      merged.sort((a, b) =>
          DateTime.parse(b[stamp]).compareTo(DateTime.parse(a[stamp])));
    }
    if (k == 'checkups') {
      merged
          .sort((a, b) => (a['weekNumber'] as int).compareTo(b['weekNumber']));
    }
    if (k == 'contractionLogs') {
      for (int i = 0; i < merged.length; i++) {
        final gap = i + 1 < merged.length
            ? DateTime.parse(merged[i]['startTime'])
                .difference(DateTime.parse(merged[i + 1]['startTime']))
                .inSeconds
            : 0;
        merged[i] = <String, dynamic>{
          ...merged[i],
          'intervalSec': gap > 0 && gap < 7200 ? gap : null
        };
      }
    }
    result[k] = merged;
  }
  return result;
}
