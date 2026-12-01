// The native start at login on Windows: enabled, read back from the
// registry, disabled. Run on a Windows host with
// `flutter test test/app_launch_at_login_test_manual.dart`.
//
// A throwaway id and display name, never the ones of a real app (enabling
// then disabling them would remove the real app's own setting). The Run key
// value is removed at the end, even when the test fails.
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:process_run/process_run.dart';
// The native one, even under flutter test (appLaunchAtLoginCreate answers
// null there).
import 'package:tekartik_app_flutter_window/src/app_launch_at_login_io.dart';

const _id = 'com.tekartik.app_window_test';
const _displayName = 'App window test';
const _runKey = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
const _startupApprovedKey =
    r'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run';

/// The `reg query` output for the value [_id] of [key], null when there is
/// none.
Future<String?> _regQuery(String key) async {
  var result = await runExecutableArguments('reg', ['query', key, '/v', _id]);
  return result.exitCode == 0 ? result.outText.trim() : null;
}

void main() {
  test('enable with arguments, read the Run key, disable', () async {
    var launchAtLogin = appLaunchAtLoginCreateNative(
      id: _id,
      displayName: _displayName,
    );
    expect(launchAtLogin, isNotNull);
    launchAtLogin!;
    try {
      expect(
        launchAtLogin.isEnabled,
        isFalse,
        reason: 'left by a previous run? reg delete $_runKey /v $_id',
      );
      expect(launchAtLogin.enable(arguments: ['--hidden']), isTrue);
      expect(launchAtLogin.isEnabled, isTrue);

      var run = await _regQuery(_runKey);
      // ignore: avoid_print
      print('Run key:\n$run');
      expect(run, isNotNull);
      var line = run!
          .split('\n')
          .map((line) => line.trim())
          .firstWhere((line) => line.startsWith(_id));
      // <id> REG_SZ <executable, quoted when it holds a space> --hidden
      var executable = Platform.resolvedExecutable;
      var quoted = executable.contains(' ') ? '"$executable"' : executable;
      expect(line, matches(RegExp(r'^\S+\s+REG_SZ\s+')));
      expect(line, endsWith('$quoted --hidden'));
      var approved = await _regQuery(_startupApprovedKey);
      // ignore: avoid_print
      print('StartupApproved key:\n$approved');
      expect(approved, contains('REG_BINARY'));

      // Enabled again: replaced, still one value.
      expect(launchAtLogin.enable(arguments: ['--hidden']), isTrue);
      expect(launchAtLogin.isEnabled, isTrue);

      expect(launchAtLogin.disable(), isTrue);
      expect(launchAtLogin.isEnabled, isFalse);
      expect(await _regQuery(_runKey), isNull);
      expect(await _regQuery(_startupApprovedKey), isNull);
      // Not set: still true.
      expect(launchAtLogin.disable(), isTrue);
    } finally {
      // Never left behind.
      launchAtLogin.disable();
      launchAtLogin.dispose();
    }
  }, skip: Platform.isWindows ? false : 'Windows host only');
}
