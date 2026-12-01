/// Starting the app when the user logs in (Windows: a value of the Run key
/// of the user, `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`, named
/// after the id; macOS 13+: the app registered as a login item; Linux: an
/// XDG autostart `.desktop` file named after the id), through nativeapi.
///
/// From `appLaunchAtLoginCreate(id:, displayName:)`, or an
/// `AppLaunchAtLoginMemory` in tests. The setting belongs to the system:
/// [isEnabled] reads it each time (the user may change it in the Task
/// Manager or the System Settings), [dispose] keeps it.
abstract class AppLaunchAtLogin {
  /// Whether the app is set to start at login (on Windows false too when
  /// the user switched it off in the Task Manager; on macOS false while the
  /// login item waits for the user's approval).
  bool get isEnabled;

  /// Sets this app (`Platform.resolvedExecutable`) to start at login with
  /// [arguments] (none by default, e.g. `['--hidden']` to start in the tray
  /// icon); returns false when the platform refused.
  ///
  /// On Windows it replaces a previous setting of the same id (a new path,
  /// new arguments) and clears a switch-off made in the Task Manager. On
  /// macOS the app starts without [arguments] (the system passes none to a
  /// login item), and false is returned while the user has to approve it
  /// in System Settings > General > Login Items.
  bool enable({List<String> arguments = const []});

  /// Stops the app from starting at login; returns false when the platform
  /// refused (true when it was not set).
  bool disable();

  /// Releases this object; the setting stays as it is.
  void dispose();
}
