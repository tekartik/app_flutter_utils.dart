import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_flutter_window/app_launch_at_login.dart';
import 'package:tekartik_app_flutter_window/app_launch_at_login_memory.dart';

void main() {
  group('AppLaunchAtLoginMemory', () {
    test('enable, disable, dispose', () {
      var memory = AppLaunchAtLoginMemory();
      AppLaunchAtLogin launchAtLogin = memory;
      expect(launchAtLogin.isEnabled, isFalse);
      expect(memory.arguments, isNull);
      expect(launchAtLogin.enable(arguments: ['--hidden']), isTrue);
      expect(launchAtLogin.isEnabled, isTrue);
      expect(memory.arguments, ['--hidden']);
      expect(launchAtLogin.enable(), isTrue);
      expect(memory.arguments, isEmpty);
      expect(launchAtLogin.disable(), isTrue);
      expect(launchAtLogin.isEnabled, isFalse);
      // Not set: still true.
      expect(launchAtLogin.disable(), isTrue);
      expect(memory.enableCount, 2);
      expect(memory.disableCount, 2);
      launchAtLogin.dispose();
      expect(memory.isDisposed, isTrue);
    });

    test('set outside the app, refused', () {
      // Enabled before (the last run), then switched off in the Task Manager.
      var memory = AppLaunchAtLoginMemory(isEnabled: true);
      expect(memory.isEnabled, isTrue);
      memory.isEnabled = false;
      expect(memory.isEnabled, isFalse);
      memory.refused = true;
      expect(memory.enable(arguments: ['--hidden']), isFalse);
      expect(memory.isEnabled, isFalse);
      expect(memory.arguments, isNull);
      memory
        ..refused = false
        ..enable();
      memory.refused = true;
      expect(memory.disable(), isFalse);
      expect(memory.isEnabled, isTrue);
    });
  });
}
