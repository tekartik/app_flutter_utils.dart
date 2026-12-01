import 'dart:io';

import 'package:nativeapi/nativeapi.dart' as native;

import 'app_tray.dart';

/// True on Linux, macOS and Windows, the platforms with a tray icon.
bool get appTraySupported =>
    Platform.isLinux || Platform.isMacOS || Platform.isWindows;

/// True under `flutter test`, where there is no tray (and the native library
/// may not even be built).
bool get _isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');

/// Creates the tray icon, null where there is none: not Linux, macOS or
/// Windows, under `flutter test`, or a native failure (caught). The caller
/// disposes it.
AppTray? appTrayCreate() {
  if (!appTraySupported || _isFlutterTest) {
    return null;
  }
  return appTrayCreateNative();
}

/// Creates the native tray icon even under `flutter test` (a manual test on
/// a desktop host), null where the platform has none or on a native failure
/// (caught). Not exported: apps call `appTrayCreate()`.
AppTray? appTrayCreateNative() {
  try {
    if (!native.TrayManager.instance.isSupported()) {
      return null;
    }
    var trayIcon = native.TrayIcon.create();
    if (trayIcon == null) {
      return null;
    }
    return _AppTrayNative(trayIcon);
  } catch (_) {
    return null;
  }
}

/// A native menu item and its click listener, kept so that neither is
/// finalized while the menu shows the item.
class _NativeMenuItem {
  final native.MenuItem item;
  final native.ListenerId listenerId;

  _NativeMenuItem(this.item, this.listenerId);

  void dispose() {
    item.removeListener(listenerId);
    item.dispose();
  }
}

/// The tray icon of nativeapi.
class _AppTrayNative implements AppTray {
  final native.TrayIcon _trayIcon;

  /// Listened to from the start: on Windows and macOS the native side only
  /// handles the clicks (the menu opening on its trigger included) once a
  /// listener is added.
  late final native.ListenerId _listenerId;

  /// The image shown, kept while shown.
  native.Image? _image;

  /// The menu shown and its items, kept while shown.
  native.Menu? _menu;
  var _menuItems = <_NativeMenuItem>[];

  var _disposed = false;

  @override
  void Function()? onClicked;

  _AppTrayNative(this._trayIcon) {
    _listenerId = _trayIcon.addListener(_onEvent);
    // On macOS a status item opens its menu on a click; elsewhere on a right
    // click, the left click being the app's (onClicked).
    _trayIcon.setContextMenuTrigger(
      Platform.isMacOS
          ? native.ContextMenuTrigger.clicked
          : native.ContextMenuTrigger.rightClicked,
    );
    _trayIcon.setVisible(true);
  }

  void _onEvent(native.TrayIconEvent event) {
    if (_disposed) {
      return;
    }
    switch (event) {
      case native.TrayIconClickedEvent():
        // On macOS the click opens the menu (reported too): not the app's.
        if (Platform.isMacOS && _menu != null) {
          break;
        }
        onClicked?.call();
      case native.TrayIconRightClickedEvent():
      case native.TrayIconDoubleClickedEvent():
        break;
    }
  }

  @override
  void setIcon(String path, {bool template = false}) {
    if (_disposed) {
      return;
    }
    var image = native.Image.fromFile(path);
    if (image == null) {
      throw ArgumentError.value(path, 'path', 'not an image');
    }
    _trayIcon.isIconTemplate = template;
    _trayIcon.icon = image;
    _image?.dispose();
    _image = image;
  }

  @override
  void setTooltip(String tooltip) {
    if (_disposed) {
      return;
    }
    _trayIcon.setTooltip(tooltip);
  }

  @override
  void setMenu(List<AppTrayItem> items) {
    if (_disposed) {
      return;
    }
    native.Menu? menu;
    var menuItems = <_NativeMenuItem>[];
    if (items.isNotEmpty) {
      menu = native.Menu.create();
      if (menu == null) {
        throw StateError('Cannot create the tray menu');
      }
      for (var item in items) {
        if (item.isSeparator) {
          menu.addSeparator();
          continue;
        }
        var checked = item.checked;
        var menuItem = native.MenuItem.createWithLabelAndType(
          item.label,
          checked == null
              ? native.MenuItemType.normal
              : native.MenuItemType.checkbox,
        );
        if (menuItem == null) {
          throw StateError('Cannot create the tray menu item ${item.label}');
        }
        // Before adding it: Windows reads them when the item is added.
        if (checked != null) {
          menuItem.state = checked
              ? native.MenuItemState.checked
              : native.MenuItemState.unchecked;
        }
        menuItem.isEnabled = item.enabled;
        var onSelected = item.onSelected;
        var enabled = item.enabled;
        var listenerId = menuItem.addListener((event) {
          if (!_disposed &&
              enabled &&
              event is native.MenuItemClickedEvent &&
              onSelected != null) {
            onSelected();
          }
        });
        menuItems.add(_NativeMenuItem(menuItem, listenerId));
        menu.addItem(menuItem);
      }
    }
    _trayIcon.setContextMenu(menu);
    _disposeMenu();
    _menu = menu;
    _menuItems = menuItems;
  }

  /// Releases the menu that was shown (no longer the tray's).
  void _disposeMenu() {
    for (var menuItem in _menuItems) {
      menuItem.dispose();
    }
    _menuItems = [];
    _menu?.dispose();
    _menu = null;
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    onClicked = null;
    _trayIcon.removeListener(_listenerId);
    _trayIcon.setVisible(false);
    _trayIcon.setContextMenu(null);
    _disposeMenu();
    // The last reference: the icon leaves the tray.
    _trayIcon.dispose();
    _image?.dispose();
    _image = null;
  }
}
