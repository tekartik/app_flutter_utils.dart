import 'app_launch_at_login.dart';

/// An [AppLaunchAtLogin] in memory for tests and previews.
///
/// [isEnabled] is a plain value (set it to play a setting made outside the
/// app, in the Task Manager); [enable] and [disable] change it and record
/// their calls. [refused] makes them fail as a refusing platform would.
class AppLaunchAtLoginMemory implements AppLaunchAtLogin {
  /// Not enabled at first unless [isEnabled] is true; [refused] true makes
  /// [enable] and [disable] answer false without changing anything.
  AppLaunchAtLoginMemory({this.isEnabled = false, this.refused = false});

  @override
  bool isEnabled;

  /// True to make [enable] and [disable] fail (return false, nothing
  /// changed), as a platform refusing them.
  bool refused;

  /// The arguments of the last successful [enable], null before.
  List<String>? arguments;

  /// How many times [enable] was called (refused calls included).
  var enableCount = 0;

  /// How many times [disable] was called (refused calls included).
  var disableCount = 0;

  /// True once [dispose] was called.
  var isDisposed = false;

  @override
  bool enable({List<String> arguments = const []}) {
    enableCount++;
    if (refused) {
      return false;
    }
    this.arguments = List<String>.unmodifiable(arguments);
    isEnabled = true;
    return true;
  }

  @override
  bool disable() {
    disableCount++;
    if (refused) {
      return false;
    }
    isEnabled = false;
    return true;
  }

  @override
  void dispose() => isDisposed = true;
}
