/// An item of the menu of the tray icon ([AppTray.setMenu]): a plain item, a
/// check item (a check mark in front of its label when [checked] is true) or
/// a separator line.
///
/// The menu shows the items as given: after a change (a check item chosen),
/// set the menu again with the new values.
class AppTrayItem {
  /// The text shown in the menu, and the name `AppTrayMemory.simulateSelect`
  /// finds the item by; empty for a separator.
  final String label;

  /// True for a separator line ([AppTrayItem.separator]), which cannot be
  /// chosen.
  final bool isSeparator;

  /// Null for a plain item; true or false for a check item, shown checked or
  /// not.
  final bool? checked;

  /// False to show the item greyed out: it cannot be chosen, its
  /// [onSelected] is never called (true by default; false for a separator).
  final bool enabled;

  /// Called when the user chooses the item in the menu; null: nothing.
  final void Function()? onSelected;

  /// An item showing [label]; [onSelected] is called when the user chooses
  /// it. [checked] (null by default) makes it a check item, shown checked
  /// when true; [enabled] false shows it greyed out, impossible to choose.
  const AppTrayItem(
    this.label, {
    this.onSelected,
    this.checked,
    this.enabled = true,
  }) : isSeparator = false;

  /// A separator line between two groups of items.
  const AppTrayItem.separator()
    : label = '',
      isSeparator = true,
      checked = null,
      enabled = false,
      onSelected = null;

  /// A debug text, such as `AppTrayItem(Start at login, checked: true)`.
  @override
  String toString() => isSeparator
      ? 'AppTrayItem.separator()'
      : 'AppTrayItem($label${checked == null ? '' : ', checked: $checked'}'
            '${enabled ? '' : ', disabled'})';
}

/// The icon of the app in the notification area (Windows), the menu bar
/// (macOS), the tray (Linux, where the desktop shows one: KDE, GNOME with
/// the AppIndicator extension).
///
/// From `appTrayCreate()`, or an `AppTrayMemory` in tests. Shown once
/// created (with a default icon on Windows until [setIcon]: set it first).
/// The calls are synchronous like the native ones; [dispose] removes the
/// icon.
abstract class AppTray {
  /// Sets the image of the icon from the file [path] (an absolute path): a
  /// .png on every platform (a .ico also works on Windows), small and
  /// square (32x32 or 64x64 pixels, the platform scales it).
  ///
  /// [template] (false by default): a macOS template image, black and
  /// transparent, that the menu bar tints for its light or dark appearance
  /// (Windows and Linux draw it in the color of the taskbar text).
  ///
  /// Throws an [ArgumentError] when the file cannot be read as an image (a
  /// missing file, a path relative to nothing).
  void setIcon(String path, {bool template = false});

  /// Sets the text shown when the pointer rests on the icon (the app name,
  /// its state).
  void setTooltip(String tooltip);

  /// Sets the menu of the icon to [items] (replacing the previous one),
  /// opened by a right click (Windows, Linux) or a click (macOS). Each
  /// item's [AppTrayItem.onSelected] is called when chosen. Set it again to
  /// change an item (a check item's state); an empty list removes the menu.
  void setMenu(List<AppTrayItem> items);

  /// Called on a (left) click of the icon where the platform reports it
  /// (Windows, twice on a double click; KDE; on GNOME a click opens the
  /// menu); on macOS a click opens the menu, it is called there only while
  /// no menu is set. Null (the default): nothing. Typically shows and
  /// focuses the app window; give the menu a "Show" item too.
  abstract void Function()? onClicked;

  /// Removes the icon and releases it (its menu included); the object is
  /// not usable afterwards.
  void dispose();
}
