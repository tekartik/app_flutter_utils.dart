/// The icon of the app in the notification area (Windows), the menu bar
/// (macOS) or the tray (Linux) behind one [AppTray] interface, nativeapi
/// underneath: its image, its tooltip, its menu of [AppTrayItem]s, its
/// clicks.
///
/// Apps use it instead of nativeapi: [appTrayCreate] answers null where
/// there is no tray (the web, mobile, `flutter test`), where `AppTrayMemory`
/// (`app_tray_memory.dart`) stands in for tests. Together with
/// `AppWindow.hide()` (`app_window.dart`), an app keeps running in its tray
/// icon with its window hidden.
library;

export 'src/app_tray.dart' show AppTray, AppTrayItem;
export 'src/app_tray_factory.dart' show appTrayCreate, appTraySupported;
