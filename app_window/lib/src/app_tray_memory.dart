import 'app_tray.dart';

/// An [AppTray] in memory for tests and previews.
///
/// The calls are recorded in plain fields ([iconPath], [template],
/// [tooltip], [items], [isDisposed]); [simulateClick] and [simulateSelect]
/// play the user clicking the icon and choosing an item of its menu.
class AppTrayMemory implements AppTray {
  /// The file of the last [setIcon], null before.
  String? iconPath;

  /// The template flag of the last [setIcon] (false before).
  bool template = false;

  /// The last [setTooltip], null before.
  String? tooltip;

  /// The menu of the last [setMenu] (an unmodifiable copy), empty before.
  List<AppTrayItem> items = const [];

  /// True once [dispose] was called.
  bool isDisposed = false;

  @override
  void Function()? onClicked;

  @override
  void setIcon(String path, {bool template = false}) {
    iconPath = path;
    this.template = template;
  }

  @override
  void setTooltip(String tooltip) => this.tooltip = tooltip;

  @override
  void setMenu(List<AppTrayItem> items) =>
      this.items = List<AppTrayItem>.unmodifiable(items);

  @override
  void dispose() => isDisposed = true;

  /// The user clicks the icon: [onClicked] is called (nothing when null).
  void simulateClick() => onClicked?.call();

  /// The user chooses the item of [items] labelled [label]: its
  /// [AppTrayItem.onSelected] is called (nothing when null).
  ///
  /// Throws a [StateError] when the menu has no such item (separators never
  /// match) or the item is disabled ([AppTrayItem.enabled] false), as the
  /// user could not choose it.
  void simulateSelect(String label) {
    var item = items
        .where((item) => !item.isSeparator && item.label == label)
        .firstOrNull;
    if (item == null) {
      throw StateError('No tray menu item "$label" in $items');
    }
    if (!item.enabled) {
      throw StateError('Tray menu item "$label" is disabled');
    }
    item.onSelected?.call();
  }
}
