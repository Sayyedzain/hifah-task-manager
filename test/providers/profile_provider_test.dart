import 'package:flutter_test/flutter_test.dart';
import 'package:hifah_task_manager/providers/profile_provider.dart';

void main() {
  group('ProfileProvider', () {
    test('updates a valid display name', () {
      final provider = ProfileProvider();

      provider.updateDisplayName('  Alex Morgan  ');

      expect(provider.displayName, 'Alex Morgan');
    });

    test('does not replace the name with an empty value', () {
      final provider = ProfileProvider();

      provider.updateDisplayName('   ');

      expect(provider.displayName, 'Livia Vaccaro');
    });

    test('updates notification preference', () {
      final provider = ProfileProvider();

      provider.setNotificationsEnabled(false);

      expect(provider.notificationsEnabled, isFalse);
    });
  });
}
