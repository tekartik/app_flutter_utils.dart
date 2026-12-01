import 'app_tray.dart';

/// False: no tray icon on this platform (the web).
bool get appTraySupported => false;

/// Null: no tray icon on this platform (the web).
AppTray? appTrayCreate() => null;
