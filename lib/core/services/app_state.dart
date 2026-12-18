import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../constants/pregnancy_data.dart';
import '../models/models.dart';
import 'sync_service.dart';

const _uuid = Uuid();

class BumpAppState {
  final bool loaded;
  final PregnancyConfig config;
  final List<KickSession> kickSessions;
  final List<ContractionLog> contractionLogs;
  final List<HealthMetric> healthMetrics;
  final List<CheckupItem> checkups;
  final List<ChecklistItem> checklist;
  final List<DiaryEntry> diaryEntries;
  final Map<String, bool> todayHabits;
  final List<String> todayMoods;
  final String todayDateKey;

  const BumpAppState({
    this.loaded = false,
    required this.config,
    this.kickSessions = const [],
    this.contractionLogs = const [],
    this.healthMetrics = const [],
    this.checkups = const [],
    this.checklist = const [],
    this.diaryEntries = const [],
    this.todayHabits = const {},
    this.todayMoods = const [],
    this.todayDateKey = '',
  });

  BumpAppState copyWith({
    bool? loaded,
    PregnancyConfig? config,
    List<KickSession>? kickSessions,
    List<ContractionLog>? contractionLogs,
    List<HealthMetric>? healthMetrics,
    List<CheckupItem>? checkups,
    List<ChecklistItem>? checklist,
    List<DiaryEntry>? diaryEntries,
    Map<String, bool>? todayHabits,
    List<String>? todayMoods,
    String? todayDateKey,
  }) {
    return BumpAppState(
      loaded: loaded ?? this.loaded,
      config: config ?? this.config,
      kickSessions: kickSessions ?? this.kickSessions,
      contractionLogs: contractionLogs ?? this.contractionLogs,
      healthMetrics: healthMetrics ?? this.healthMetrics,
      checkups: checkups ?? this.checkups,
      checklist: checklist ?? this.checklist,
      diaryEntries: diaryEntries ?? this.diaryEntries,
      todayHabits: todayHabits ?? this.todayHabits,
      todayMoods: todayMoods ?? this.todayMoods,
      todayDateKey: todayDateKey ?? this.todayDateKey,
    );
  }
}

class BumpAppNotifier extends StateNotifier<BumpAppState> {
  static const _storageKey = 'xiaoman_bump_app_state_v1';

  BumpAppNotifier() : super(BumpAppState(config: PregnancyConfig.initial())) {
    _load();
  }

  static String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final todayKey = _dateKey(DateTime.now());

    if (raw == null) {
      final initialConfig = PregnancyConfig.initial();
      state = BumpAppState(
        loaded: true,
        config: initialConfig,
        checkups: _buildDefaultCheckups(initialConfig.lmpDate),
        checklist: _buildDefaultChecklist(),
        todayHabits: _defaultHabits(),
        todayDateKey: todayKey,
      );
      return;
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final config = PregnancyConfig.fromJson(map['config'] as Map<String, dynamic>);
      final savedDateKey = map['todayDateKey'] as String? ?? '';
      final habits = savedDateKey == todayKey
          ? Map<String, bool>.from(map['todayHabits'] as Map? ?? _defaultHabits())
          : _defaultHabits();
      final moods = savedDateKey == todayKey
          ? (map['todayMoods'] as List<dynamic>? ?? []).map((e) => e as String).toList()
          : <String>[];

      state = BumpAppState(
        loaded: true,
        config: config,
        kickSessions: (map['kickSessions'] as List<dynamic>? ?? [])
            .map((e) => KickSession.fromJson(e as Map<String, dynamic>))
            .toList(),
        contractionLogs: (map['contractionLogs'] as List<dynamic>? ?? [])
            .map((e) => ContractionLog.fromJson(e as Map<String, dynamic>))
            .toList(),
        healthMetrics: (map['healthMetrics'] as List<dynamic>? ?? [])
            .map((e) => HealthMetric.fromJson(e as Map<String, dynamic>))
            .toList(),
        checkups: (map['checkups'] as List<dynamic>? ?? [])
            .map((e) => CheckupItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        checklist: (map['checklist'] as List<dynamic>? ?? [])
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        diaryEntries: (map['diaryEntries'] as List<dynamic>? ?? [])
            .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        todayHabits: habits,
        todayMoods: moods,
        todayDateKey: todayKey,
      );
    } catch (_) {
      final initialConfig = PregnancyConfig.initial();
      state = BumpAppState(
        loaded: true,
        config: initialConfig,
        checkups: _buildDefaultCheckups(initialConfig.lmpDate),
        checklist: _buildDefaultChecklist(),
        todayHabits: _defaultHabits(),
        todayDateKey: todayKey,
      );
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'config': state.config.toJson(),
      'kickSessions': state.kickSessions.map((e) => e.toJson()).toList(),
      'contractionLogs': state.contractionLogs.map((e) => e.toJson()).toList(),
      'healthMetrics': state.healthMetrics.map((e) => e.toJson()).toList(),
      'checkups': state.checkups.map((e) => e.toJson()).toList(),
      'checklist': state.checklist.map((e) => e.toJson()).toList(),
      'diaryEntries': state.diaryEntries.map((e) => e.toJson()).toList(),
      'todayHabits': state.todayHabits,
      'todayMoods': state.todayMoods,
      'todayDateKey': state.todayDateKey,
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  static Map<String, bool> _defaultHabits() => {
        '钙片 / 维生素': false,
        '饮水 1500ml': false,
        '晚间散步 20 分钟': false,
        '记录今日胎动': false,
      };

  static List<CheckupItem> _buildDefaultCheckups(DateTime lmpDate) {
    return PregnancyData.defaultCheckupTemplates.map((tpl) {
      final week = tpl['week'] as int;
      return CheckupItem(
        id: _uuid.v4(),
        weekNumber: week,
        title: tpl['title'] as String,
        description: tpl['desc'] as String,
        scheduledDate: lmpDate.add(Duration(days: week * 7)),
      );
    }).toList();
  }

  static List<ChecklistItem> _buildDefaultChecklist() {
    return PregnancyData.defaultChecklistTemplates.map((tpl) {
      return ChecklistItem(
        id: _uuid.v4(),
        category: tpl['category'] as String,
        title: tpl['title'] as String,
        quantity: tpl['qty'] as int,
      );
    }).toList();
  }

  Future<void> completeOnboarding(PregnancyConfig newConfig) async {
    final finalized = newConfig.copyWith(isInitialized: true);
    state = state.copyWith(
      config: finalized,
      checkups: _buildDefaultCheckups(finalized.lmpDate),
      checklist: state.checklist.isEmpty ? _buildDefaultChecklist() : state.checklist,
    );
    await _persist();
  }

  Future<void> updateConfig(PregnancyConfig config) async {
    state = state.copyWith(config: config);
    await _persist();
  }

  Future<void> toggleHabit(String key) async {
    final updated = Map<String, bool>.from(state.todayHabits);
    updated[key] = !(updated[key] ?? false);
    state = state.copyWith(todayHabits: updated, todayDateKey: _dateKey(DateTime.now()));
    await _persist();
  }

  Future<void> toggleMood(String mood) async {
    final updated = List<String>.from(state.todayMoods);
    if (updated.contains(mood)) {
      updated.remove(mood);
    } else {
      updated.add(mood);
    }
    state = state.copyWith(todayMoods: updated, todayDateKey: _dateKey(DateTime.now()));
    await _persist();
  }

  Future<void> addKickSession(KickSession session) async {
    final updated = [session, ...state.kickSessions];
    final habits = Map<String, bool>.from(state.todayHabits);
    habits['记录今日胎动'] = true;
    state = state.copyWith(kickSessions: updated, todayHabits: habits);
    await _persist();
  }

  Future<void> deleteKickSession(String id) async {
    state = state.copyWith(
      kickSessions: state.kickSessions.where((e) => e.id != id).toList(),
    );
    await _persist();
  }

  Future<void> addContractionLog(ContractionLog log) async {
    state = state.copyWith(contractionLogs: [log, ...state.contractionLogs]);
    await _persist();
  }

  Future<void> clearContractionLogs() async {
    state = state.copyWith(contractionLogs: []);
    await _persist();
  }

  Future<void> addHealthMetric(HealthMetric metric) async {
    final updated = [metric, ...state.healthMetrics]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    state = state.copyWith(healthMetrics: updated);
    await _persist();
  }

  Future<void> deleteHealthMetric(String id) async {
    state = state.copyWith(
      healthMetrics: state.healthMetrics.where((e) => e.id != id).toList(),
    );
    await _persist();
  }

  Future<void> addCheckup(CheckupItem item) async {
    final updated = [...state.checkups, item]
      ..sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    state = state.copyWith(checkups: updated);
    await _persist();
  }

  Future<void> updateCheckup(CheckupItem item) async {
    final updated = state.checkups.map((e) => e.id == item.id ? item : e).toList()
      ..sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    state = state.copyWith(checkups: updated);
    await _persist();
  }

  Future<void> toggleChecklistItem(String id) async {
    final updated = state.checklist
        .map((e) => e.id == id ? e.copyWith(isChecked: !e.isChecked) : e)
        .toList();
    state = state.copyWith(checklist: updated);
    await _persist();
  }

  Future<void> addChecklistItem({
    required String category,
    required String title,
    int quantity = 1,
    String? note,
  }) async {
    final item = ChecklistItem(
      id: _uuid.v4(),
      category: category,
      title: title,
      quantity: quantity,
      note: note,
    );
    state = state.copyWith(checklist: [item, ...state.checklist]);
    await _persist();
  }

  Future<void> deleteChecklistItem(String id) async {
    state = state.copyWith(
      checklist: state.checklist.where((e) => e.id != id).toList(),
    );
    await _persist();
  }

  Future<void> addDiaryEntry({
    required String content,
    List<String> imagePaths = const [],
  }) async {
    final entry = DiaryEntry(
      id: _uuid.v4(),
      weekNumber: state.config.currentWeek,
      authorRole: state.config.role,
      content: content,
      imagePaths: imagePaths,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(diaryEntries: [entry, ...state.diaryEntries]);
    await _persist();
  }

  Future<void> deleteDiaryEntry(String id) async {
    state = state.copyWith(
      diaryEntries: state.diaryEntries.where((e) => e.id != id).toList(),
    );
    await _persist();
  }

  Map<String, dynamic> toSyncPayload() => {
        'lmpDate': state.config.lmpDate.toIso8601String(),
        'dueDate': state.config.dueDate.toIso8601String(),
        'babyNickname': state.config.babyNickname,
        'preHeightCm': state.config.preHeightCm,
        'preWeightKg': state.config.preWeightKg,
        'kickSessions': state.kickSessions.map((e) => e.toJson()).toList(),
        'contractionLogs': state.contractionLogs.map((e) => e.toJson()).toList(),
        'healthMetrics': state.healthMetrics.map((e) => e.toJson()).toList(),
        'checkups': state.checkups.map((e) => e.toJson()).toList(),
        'checklist': state.checklist.map((e) => e.toJson()).toList(),
        'diaryEntries': state.diaryEntries.map((e) => e.toJson()).toList(),
      };

  Future<String?> pushToCloud() async {
    final ready = await FamilySyncService.instance.initIfConfigured(
      url: state.config.supabaseUrl,
      anonKey: state.config.supabaseAnonKey,
    );
    if (!ready) return '请先填写有效的 Supabase URL 和 Anon Key';
    return FamilySyncService.instance.pushSnapshot(
      inviteCode: state.config.inviteCode,
      snapshot: toSyncPayload(),
    );
  }

  Future<String?> pullFromCloud() async {
    final ready = await FamilySyncService.instance.initIfConfigured(
      url: state.config.supabaseUrl,
      anonKey: state.config.supabaseAnonKey,
    );
    if (!ready) return '请先填写有效的 Supabase URL 和 Anon Key';
    final (payload, error) =
        await FamilySyncService.instance.pullSnapshot(state.config.inviteCode);
    if (error != null || payload == null) return error ?? '拉取失败';

    final updatedConfig = state.config.copyWith(
      lmpDate: payload['lmpDate'] != null
          ? DateTime.parse(payload['lmpDate'] as String)
          : state.config.lmpDate,
      dueDate: payload['dueDate'] != null
          ? DateTime.parse(payload['dueDate'] as String)
          : state.config.dueDate,
      babyNickname: payload['babyNickname'] as String? ?? state.config.babyNickname,
      preHeightCm: (payload['preHeightCm'] as num?)?.toDouble() ?? state.config.preHeightCm,
      preWeightKg: (payload['preWeightKg'] as num?)?.toDouble() ?? state.config.preWeightKg,
    );

    state = state.copyWith(
      config: updatedConfig,
      kickSessions: (payload['kickSessions'] as List<dynamic>? ?? [])
          .map((e) => KickSession.fromJson(e as Map<String, dynamic>))
          .toList(),
      contractionLogs: (payload['contractionLogs'] as List<dynamic>? ?? [])
          .map((e) => ContractionLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      healthMetrics: (payload['healthMetrics'] as List<dynamic>? ?? [])
          .map((e) => HealthMetric.fromJson(e as Map<String, dynamic>))
          .toList(),
      checkups: (payload['checkups'] as List<dynamic>? ?? [])
          .map((e) => CheckupItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      checklist: (payload['checklist'] as List<dynamic>? ?? [])
          .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      diaryEntries: (payload['diaryEntries'] as List<dynamic>? ?? [])
          .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    await _persist();
    return null;
  }

  String exportAllAsJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'exportedAt': DateTime.now().toIso8601String(),
      'config': state.config.toJson(),
      'kickSessions': state.kickSessions.map((e) => e.toJson()).toList(),
      'contractionLogs': state.contractionLogs.map((e) => e.toJson()).toList(),
      'healthMetrics': state.healthMetrics.map((e) => e.toJson()).toList(),
      'checkups': state.checkups.map((e) => e.toJson()).toList(),
      'checklist': state.checklist.map((e) => e.toJson()).toList(),
      'diaryEntries': state.diaryEntries.map((e) => e.toJson()).toList(),
    });
  }
}

final bumpAppProvider = StateNotifierProvider<BumpAppNotifier, BumpAppState>(
  (ref) => BumpAppNotifier(),
);
