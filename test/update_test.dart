import 'package:flutter_test/flutter_test.dart';
import 'package:xiaoman_bump/core/services/app_update_service.dart';

void main() {
  group('AppUpdateService version comparison', () {
    test('normalizes leading v and build metadata', () {
      expect(AppUpdateService.normalizeVersion('v2.2.0'), '2.2.0');
      expect(AppUpdateService.normalizeVersion('V2.2.0+220'), '2.2.0');
      expect(AppUpdateService.normalizeVersion('2.1.0-beta'), '2.1.0');
    });

    test('detects newer semantic versions accurately', () {
      expect(AppUpdateService.isNewerVersion('v2.2.0', '2.1.0'), isTrue);
      expect(AppUpdateService.isNewerVersion('2.10.0', '2.2.0'), isTrue);
      expect(AppUpdateService.isNewerVersion('3.0.0', '2.9.9'), isTrue);
      expect(AppUpdateService.isNewerVersion('v2.2.0', '2.2.0'), isFalse);
      expect(AppUpdateService.isNewerVersion('2.1.9', '2.2.0'), isFalse);
    });
  });
}
