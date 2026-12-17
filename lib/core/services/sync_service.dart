import 'package:supabase_flutter/supabase_flutter.dart';

/// 轻量级双人家庭云同步服务（基于 Supabase）
/// 支持通过 --dart-define 注入，或在 App 运行时由用户手动开启
class FamilySyncService {
  FamilySyncService._();
  static final FamilySyncService instance = FamilySyncService._();

  bool _initialized = false;
  bool get isReady => _initialized;

  static const String envUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  Future<bool> initIfConfigured({String? url, String? anonKey}) async {
    if (_initialized) return true;
    final targetUrl = (url ?? envUrl).trim();
    final targetKey = (anonKey ?? envAnonKey).trim();
    if (targetUrl.isEmpty || targetKey.isEmpty) return false;

    try {
      await Supabase.initialize(url: targetUrl, anonKey: targetKey);
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  SupabaseClient? get client => _initialized ? Supabase.instance.client : null;

  /// 将整份家庭状态快照同步到 Supabase（以 inviteCode 为房间标识，个人/夫妻自用最轻量）
  Future<String?> pushSnapshot({
    required String inviteCode,
    required Map<String, dynamic> snapshot,
  }) async {
    final c = client;
    if (c == null) return '尚未配置 Supabase URL / Anon Key';
    try {
      await c.from('family_sync_snapshots').upsert({
        'invite_code': inviteCode.toUpperCase(),
        'payload': snapshot,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'invite_code');
      return null;
    } catch (e) {
      return '上传同步失败：$e';
    }
  }

  /// 从 Supabase 拉取伴侣最新同步的数据快照
  Future<(Map<String, dynamic>?, String?)> pullSnapshot(String inviteCode) async {
    final c = client;
    if (c == null) return (null, '尚未配置 Supabase URL / Anon Key');
    try {
      final data = await c
          .from('family_sync_snapshots')
          .select('payload')
          .eq('invite_code', inviteCode.toUpperCase())
          .maybeSingle();
      if (data == null) return (null, '未找到该邀请码对应的云端数据');
      return (data['payload'] as Map<String, dynamic>?, null);
    } catch (e) {
      return (null, '拉取同步失败：$e');
    }
  }
}
