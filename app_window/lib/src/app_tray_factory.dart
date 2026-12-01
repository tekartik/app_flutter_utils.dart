export 'app_tray_unsupported.dart'
    if (dart.library.io) 'app_tray_io.dart'
    show appTrayCreate, appTraySupported;
