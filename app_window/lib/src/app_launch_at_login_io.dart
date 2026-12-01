import 'dart:io';

import 'package:nativeapi/nativeapi.dart' as native;

import 'app_launch_at_login.dart';

/// True under `flutter test`, where the start at login is not touched (and
/// the native library may not even be built).
bool get _isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');

/// The start at login of the app known as [id] (a stable identifier, e.g.
/// `com.example.my_app`) and [displayName] (shown by the OS, e.g.
/// `My App`), null where unsupported (not Linux, macOS or Windows, macOS
/// before 13, `flutter test`, a native failure). The caller disposes it.
AppLaunchAtLogin? appLaunchAtLoginCreate({
  required String id,
  required String displayName,
}) {
  if (!(Platform.isLinux || Platform.isMacOS || Platform.isWindows) ||
      _isFlutterTest) {
    return null;
  }
  return appLaunchAtLoginCreateNative(id: id, displayName: displayName);
}

/// The native start at login of [id] and [displayName] even under
/// `flutter test` (a manual test on a desktop host), null where unsupported
/// or on a native failure (caught). Not exported: apps call
/// `appLaunchAtLoginCreate()`.
AppLaunchAtLogin? appLaunchAtLoginCreateNative({
  required String id,
  required String displayName,
}) {
  try {
    if (!native.LaunchAtLogin.isSupported()) {
      return null;
    }
    var launchAtLogin = native.LaunchAtLogin.createWithIdAndDisplayName(
      id,
      displayName,
    );
    return launchAtLogin == null
        ? null
        : _AppLaunchAtLoginNative(launchAtLogin);
  } catch (_) {
    return null;
  }
}

/// The start at login of nativeapi.
class _AppLaunchAtLoginNative implements AppLaunchAtLogin {
  final native.LaunchAtLogin _launchAtLogin;

  _AppLaunchAtLoginNative(this._launchAtLogin);

  @override
  bool get isEnabled => _launchAtLogin.isEnabled;

  @override
  bool enable({List<String> arguments = const []}) {
    if (!_launchAtLogin.setProgram(Platform.resolvedExecutable, arguments)) {
      return false;
    }
    return _launchAtLogin.enable();
  }

  @override
  bool disable() => _launchAtLogin.disable();

  @override
  void dispose() => _launchAtLogin.dispose();
}
