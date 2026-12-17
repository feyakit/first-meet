import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FamilySyncService.instance.initIfConfigured();
  runApp(const ProviderScope(child: FirstMeetApp()));
}
