@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_flutter_window/app_tray.dart';

void main() {
  group('AppTrayItem', () {
    test('plain item', () {
      var selected = 0;
      var item = AppTrayItem('Show', onSelected: () => selected++);
      expect(item.label, 'Show');
      expect(item.isSeparator, isFalse);
      expect(item.checked, isNull);
      expect(item.enabled, isTrue);
      item.onSelected!();
      expect(selected, 1);
      expect(item.toString(), 'AppTrayItem(Show)');
    });

    test('check item, disabled item', () {
      const checkItem = AppTrayItem('Start at login', checked: true);
      expect(checkItem.checked, isTrue);
      expect(checkItem.onSelected, isNull);
      expect(
        checkItem.toString(),
        'AppTrayItem(Start at login, checked: true)',
      );
      const disabled = AppTrayItem('Playing', checked: false, enabled: false);
      expect(disabled.checked, isFalse);
      expect(disabled.enabled, isFalse);
      expect(
        disabled.toString(),
        'AppTrayItem(Playing, checked: false, disabled)',
      );
    });

    test('separator', () {
      const item = AppTrayItem.separator();
      expect(item.isSeparator, isTrue);
      expect(item.label, isEmpty);
      expect(item.checked, isNull);
      expect(item.enabled, isFalse);
      expect(item.onSelected, isNull);
      expect(item.toString(), 'AppTrayItem.separator()');
    });
  });

  test('appTraySupported', () {
    expect(
      appTraySupported,
      Platform.isLinux || Platform.isMacOS || Platform.isWindows,
    );
  });

  test('no tray icon under flutter test', () {
    // None, and the native library must not even be loaded.
    expect(appTrayCreate(), isNull);
  });
}
