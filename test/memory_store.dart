import 'package:xiaoman_bump/core/services/journal_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryStore implements RecordStore {
  @override
  bool get importing => false;
  @override
  Future<String?> read({bool previous = false}) async =>
      (await SharedPreferences.getInstance()).getString(JournalStore.legacy);
  @override
  Future<void> save(String raw) async {
    await (await SharedPreferences.getInstance())
        .setString(JournalStore.legacy, raw);
  }
}
