# tekartik_app_flutter_window

The app window of a Flutter desktop app (Linux, macOS, Windows) behind one
`AppWindow` interface: its size and content size, minimum size, full screen,
always on top, taskbar, title bar, title, show, hide and focus, a close
confirmation, the resize and full screen events. `window_manager` 0.7 (on
nativeapi) is underneath: apps use this package, never `window_manager`
directly. `AppWindowSizeKeeper` saves the window size and restores it at the
next launch. `AppTray` (the tray icon and its menu) and `AppLaunchAtLogin`
(start at login) are nativeapi underneath, same rule.

## Getting started

Not on pub.dev, add it as a git dependency:

```yaml
dependencies:
  tekartik_app_flutter_window:
    git:
      url: https://github.com/tekartik/app_flutter_utils.dart
      path: app_window
```

A desktop app that opens at its last size (complete app in
[example/main.dart](example/main.dart)):

```dart
import 'package:flutter/widgets.dart';
import 'package:tekartik_app_flutter_window/app_window.dart';

/// [store] keeps the size: your prefs or database (see below).
Future<void> runDesktopApp(KvStore store, Widget app) async {
  WidgetsFlutterBinding.ensureInitialized();
  var keeper = AppWindowSizeKeeper(
    store: store,
    minimumSize: const Size(400, 300),
  );
  // Before runApp: the window opens at its last size.
  await keeper.restoreAppWindow();
  // Saved 500 ms after each resize while the app runs.
  runApp(AppWindowSizeSaver(keeper: keeper, child: app));
}
```

Platforms: Linux, macOS (10.15+) and Windows, Flutter 3.47 / Dart 3.13 at
least. No runner setup. The native core is compiled by a build hook (the
Linux bundle gets `lib/libcnativeapi.so`): Linux build machines (CI included)
need `libgtk-3-dev libx11-dev libxi-dev`. On the web, Android and iOS there
is no app window: `appWindowCurrent()` is null and the keeper and the saver
do nothing, so the same `main()` runs everywhere.

## The window

```dart
import 'package:flutter/widgets.dart';
import 'package:tekartik_app_flutter_window/app_window.dart';

/// The app window, null on the web, on mobile and under `flutter test`.
AppWindow? setUpAppWindow(Future<bool> Function() confirmQuit) {
  var window = appWindowCurrent();
  if (window != null) {
    try {
      window
        ..minimumSize = const Size(400, 300)
        ..title = 'My app';
    } catch (_) {
      // A window issue must never prevent the app from starting.
    }
    // Asked when the user closes the window, it stays open on false.
    window.closeRequestHandler = confirmQuit;
  }
  // Keep it while the app runs (its handler and streams live on it).
  return window;
}

/// A kiosk: full screen, above the others, no taskbar entry, no title bar.
void enterKiosk(AppWindow window) {
  window
    ..isFullScreen = true
    ..isAlwaysOnTop = true
    ..isVisibleInTaskbar = false
    ..isTitleBarHidden = true
    ..show()
    ..focus();
}
```

- `size` / `setSize(size)`: the whole window, its frame included.
  `contentSize` (get and set): where the app draws, the title bar excluded.
- `onResized` (sizes while the user resizes) and `onFullScreenChanged`
  (`isFullScreen` set by the app, F11, the title bar button) are broadcast
  streams.
- `closeRequestHandler`: asked when the user closes the window (close
  button, Alt+F4); the window closes when it completes with true (or
  throws), stays open on false. `close()` closes it without asking.
- `hide()`: the window leaves the screen and the taskbar, the app keeps
  running; `show()` (then `focus()`) brings it back.
- `dispose()` releases the object (its streams close, its handler goes), the
  window stays.

## Tray icon and start at login

An app living in its tray icon (notification area on Windows, menu bar on
macOS, tray on Linux): closing the window hides it, a click on the icon
shows it, the menu of the icon quits.

```dart
import 'dart:io';

import 'package:tekartik_app_flutter_window/app_launch_at_login.dart';
import 'package:tekartik_app_flutter_window/app_tray.dart';
import 'package:tekartik_app_flutter_window/app_window.dart';

/// The tray icon of the app, null where there is none (the web, mobile,
/// flutter test). [iconPath]: an absolute path, see below. Keep it while
/// the app runs, dispose it before quitting.
AppTray? setUpTray(
  AppWindow window, {
  required String iconPath,
  required void Function() quit,
}) {
  var tray = appTrayCreate();
  if (tray == null) {
    return null;
  }
  // Null where unsupported.
  var launchAtLogin = appLaunchAtLoginCreate(
    id: 'com.example.my_app',
    displayName: 'My app',
  );
  void showWindow() => window
    ..show()
    ..focus();
  void setMenu() => tray.setMenu([
    AppTrayItem('Show', onSelected: showWindow),
    if (launchAtLogin != null)
      AppTrayItem(
        'Start at login',
        checked: launchAtLogin.isEnabled,
        onSelected: () {
          if (launchAtLogin.isEnabled) {
            launchAtLogin.disable();
          } else {
            // The app starts hidden, in its tray icon (not on macOS: no
            // arguments there).
            launchAtLogin.enable(arguments: ['--hidden']);
          }
          // The menu shows the new state.
          setMenu();
        },
      ),
    const AppTrayItem.separator(),
    AppTrayItem('Quit', onSelected: quit),
  ]);
  try {
    tray
      ..setIcon(iconPath, template: Platform.isMacOS)
      ..setTooltip('My app')
      ..onClicked = showWindow;
    setMenu();
  } catch (_) {
    // A tray issue must never prevent the app from starting.
  }
  // Closing the window hides it: the app stays in its tray icon.
  window.closeRequestHandler = () async {
    window.hide();
    return false;
  };
  return tray;
}
```

- `appTrayCreate()` shows the icon at once (a default one on Windows until
  `setIcon`), `dispose()` removes it. `appTraySupported`: Linux, macOS and
  Windows.
- `setIcon(path, template:)` reads a file: an absolute path, a `.png` (a
  `.ico` works too on Windows), small and square (32x32, 64x64). A Flutter
  asset is a file of the installed app: `<executable folder>/data/flutter_assets/<asset>`
  on Windows and Linux, `<executable folder>/../Frameworks/App.framework/Resources/flutter_assets/<asset>`
  on macOS (`Platform.resolvedExecutable`). `template: true` on macOS: a
  black and transparent image tinted by the menu bar. It throws an
  `ArgumentError` when the file is not an image.
- `setMenu(items)` replaces the menu: `AppTrayItem(label, onSelected:,
  checked:, enabled:)`, `AppTrayItem.separator()`. Set it again after a
  change (a check item chosen): the menu shows the items as given.
- The menu opens on a right click on Windows and Linux, on a click on
  macOS. `onClicked` is called on a left click on Windows (twice on a
  double click) and KDE; on GNOME (AppIndicator extension) a click opens
  the menu, on macOS too (`onClicked` only without a menu there): give the
  menu a "Show" item.
- `appLaunchAtLoginCreate(id:, displayName:)`: `enable(arguments:)` sets
  the running executable (`Platform.resolvedExecutable`) to start at login,
  `disable()` removes it, `isEnabled` reads the system each time. Windows:
  a value named `id` in `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`
  (`"<executable>" --hidden`, quoted when it holds a space), cleared from
  the Task Manager switch-off on `enable`; a Startup folder shortcut for an
  MSIX app. macOS 13+: the app as a login item (`SMAppService`), started
  without arguments, `enable()` false until the user approves it in System
  Settings > Login Items. Linux: `~/.config/autostart/<id>.desktop`. A
  stable `id` (reverse domain): a new one leaves the old setting behind.

## Window size saved and restored

`AppWindowSizeKeeper` keeps the size as json (`{"width":..,"height":..}`)
under `key` (`app_window_size` by default) in a `KvStore` (from
tekartik_prefs, re-exported): an sdb prefs
(`getPrefsLightSdb(sdbFactory).kvStore` of tekartik_prefs_sdb), the app prefs
(`prefs.kvStore`), or a store of the app database wrapped by
`KvStore(getString:, setString:)`, where setting a null value removes the
key.

- `restoreAppWindow()` (before `runApp`): the minimum size, then the saved
  size, never below the minimum size. It never throws.
- `AppWindowSizeSaver(keeper:, child:)` saves 500 ms (`saveDelay`) after the
  last resize event while it is in the tree; nothing is saved while the
  window is below `minimumSize`.
- `read`, `write`, `restore(window)`, `save(window)`, `autoSave(window)` for
  other flows.

The content size is kept, not the whole window: set before the window is
shown, the whole size is not exact on Linux (the window would grow by its
title bar at each launch).

## Common pitfalls

- `appWindowCurrent()` answers a new object at each call: keep the one that
  holds your `closeRequestHandler` and stream subscriptions, dispose it with
  them.
- A native failure throws: wrap the startup calls (the keeper already
  does), a window issue must not stop the app.
- Entering full screen is a resize too: an app closed while full screen
  reopens at the size of the screen (not full screen).
- `window_manager` itself: do not depend on it in the app, its next API
  break is handled here once.

## Testing

`AppWindowMemory` (`package:tekartik_app_flutter_window/app_window_memory.dart`)
keeps the values in memory, reports the changes like the native window and
plays the user and the window manager: `simulateResized`,
`simulateFullScreenChanged`, `simulateCloseRequest`; `isShown`, `isHidden`,
`focusCount`, `isClosed`, `isDisposed` record the calls. Under `flutter test`
`appWindowCurrent()` is null (the native library is not even loaded).

`AppTrayMemory` (`app_tray_memory.dart`) records `iconPath`, `template`,
`tooltip`, `items` (the last menu) and `isDisposed`; `simulateClick()` calls
`onClicked`, `simulateSelect(label)` the `onSelected` of an item (a
`StateError` when there is none or it is disabled).
`AppLaunchAtLoginMemory` (`app_launch_at_login_memory.dart`): `isEnabled`
(settable), `arguments` of the last `enable`, `refused` to make the calls
fail. Under `flutter test`, `appTrayCreate()` and `appLaunchAtLoginCreate()`
are null too; `test/app_launch_at_login_test_manual.dart` checks the native
start at login on a Windows host (a throwaway id).

Agent skill:
[tekartik-app-flutter-window-setup](skills/tekartik-app-flutter-window-setup/SKILL.md).
