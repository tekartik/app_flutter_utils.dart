/// Starting the app when the user logs in, on Linux, macOS and Windows,
/// behind one [AppLaunchAtLogin] interface, nativeapi underneath.
///
/// Apps use it instead of nativeapi: [appLaunchAtLoginCreate] answers null
/// where it is not supported (the web, mobile, `flutter test`), where
/// `AppLaunchAtLoginMemory` (`app_launch_at_login_memory.dart`) stands in
/// for tests.
library;

export 'src/app_launch_at_login.dart' show AppLaunchAtLogin;
export 'src/app_launch_at_login_factory.dart' show appLaunchAtLoginCreate;
