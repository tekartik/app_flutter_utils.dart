import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_flutter_window/app_tray.dart';
import 'package:tekartik_app_flutter_window/app_tray_memory.dart';

void main() {
  group('AppTrayMemory', () {
    test('defaults', () {
      var tray = AppTrayMemory();
      expect(tray.iconPath, isNull);
      expect(tray.template, isFalse);
      expect(tray.tooltip, isNull);
      expect(tray.items, isEmpty);
      expect(tray.onClicked, isNull);
      expect(tray.isDisposed, isFalse);
      // No click handler: nothing.
      tray.simulateClick();
    });

    test('icon, tooltip, click, dispose', () {
      var tray = AppTrayMemory();
      AppTray appTray = tray;
      var clicks = 0;
      appTray
        ..setIcon('/app/tray.png', template: true)
        ..setTooltip('My app')
        ..onClicked = () => clicks++;
      expect(tray.iconPath, '/app/tray.png');
      expect(tray.template, isTrue);
      expect(tray.tooltip, 'My app');
      tray.simulateClick();
      expect(clicks, 1);
      appTray.setIcon('/app/tray.ico');
      expect(tray.iconPath, '/app/tray.ico');
      expect(tray.template, isFalse);
      appTray.dispose();
      expect(tray.isDisposed, isTrue);
    });

    test('menu: items selected, replaced', () {
      var tray = AppTrayMemory();
      var selected = <String>[];
      var startAtLogin = false;
      void setMenu() => tray.setMenu([
        AppTrayItem('Show', onSelected: () => selected.add('Show')),
        AppTrayItem(
          'Start at login',
          checked: startAtLogin,
          onSelected: () {
            startAtLogin = !startAtLogin;
            // The new state shown: the menu set again.
            setMenu();
          },
        ),
        const AppTrayItem('Playing', enabled: false),
        const AppTrayItem.separator(),
        AppTrayItem('Quit', onSelected: () => selected.add('Quit')),
      ]);
      setMenu();
      expect(tray.items, hasLength(5));
      expect(() => tray.items.clear(), throwsUnsupportedError);
      tray.simulateSelect('Show');
      expect(selected, ['Show']);
      tray.simulateSelect('Start at login');
      expect(startAtLogin, isTrue);
      expect(tray.items[1].checked, isTrue);
      tray.simulateSelect('Quit');
      expect(selected, ['Show', 'Quit']);
      // Disabled, missing, a separator: the user could not choose them.
      expect(() => tray.simulateSelect('Playing'), throwsStateError);
      expect(() => tray.simulateSelect('Hide'), throwsStateError);
      expect(() => tray.simulateSelect(''), throwsStateError);
      tray.setMenu([]);
      expect(tray.items, isEmpty);
      expect(() => tray.simulateSelect('Show'), throwsStateError);
    });

    test('an item without onSelected', () {
      var tray = AppTrayMemory()..setMenu([const AppTrayItem('About')]);
      // Nothing happens.
      tray.simulateSelect('About');
    });
  });
}
