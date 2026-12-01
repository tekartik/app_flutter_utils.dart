## 0.1.4

- `AppWindow.hide()`: the window leaves the screen and the taskbar, the app
  keeps running, `show()` brings it back. `AppWindowMemory.isHidden`.
- `app_tray.dart`: the tray icon (notification area, menu bar, tray) behind
  `AppTray` from `appTrayCreate()` (null on the web, mobile, under
  `flutter test`): `setIcon(path, template:)`, `setTooltip`,
  `setMenu(List<AppTrayItem>)` (plain, check, disabled items, separators,
  `onSelected`), `onClicked`, `dispose`; `appTraySupported`. `AppTrayMemory`
  (`app_tray_memory.dart`) for tests.
- `app_launch_at_login.dart`: start at login behind `AppLaunchAtLogin` from
  `appLaunchAtLoginCreate(id:, displayName:)`: `isEnabled`,
  `enable(arguments:)`, `disable`, `dispose`. `AppLaunchAtLoginMemory`
  (`app_launch_at_login_memory.dart`) for tests.
- Requires `nativeapi` >= 0.6.2 (so `window_manager` 0.7).

## 0.1.3

- Requires `tekartik_prefs` 2.0.0, where `KvStore` is 2 methods (`getString`,
  `setString` with a null value removing the key) and a `PrefsLight` is no
  longer a `KvStore`: pass `prefs.kvStore` to `AppWindowSizeKeeper`, and build
  a store with `KvStore(getString: ..., setString: ...)`. No API change here.

## 0.1.2

- `AppWindow.title` (get and set): what the window switchers and the title
  bar show.
- `AppWindow.closeRequestHandler`: asked when the user closes the window
  (its close button, Alt+F4), the window stays open when it answers false
  (a confirmation first); `AppWindow.close()` closes it without asking.
  `AppWindowMemory.simulateCloseRequest()`.

## 0.1.1

- `AppWindow.contentSize` (get and set, the title bar excluded).
  `AppWindowSizeKeeper` keeps the content size: `setSize` before the window
  is shown counted the title bar as content on Linux, the window grew by
  its title bar at each launch (a size saved before is read as a content
  size, the window is one title bar taller once). `AppWindowMemory`
  `titleBarHeight`.

## 0.1.0

- Initial version: `AppWindow` (size, setSize, minimumSize, isFullScreen,
  isAlwaysOnTop, isVisibleInTaskbar, isTitleBarHidden, show, focus,
  onResized, onFullScreenChanged, dispose) from `appWindowCurrent()`,
  `window_manager` >= 0.6.0 (nativeapi) underneath on Linux, macOS and
  Windows, null elsewhere and under `flutter test`. `AppWindowMemory` for
  tests.
- `AppWindowSizeKeeper` saves the window size in a `KvStore`
  (tekartik_prefs, re-exported: an sdb prefs, the app database) and restores
  it (`restore`, `restoreAppWindow`, `save`, debounced `autoSave`), never
  below its `minimumSize`; `AppWindowSizeSaver` saves it while in the tree. Covers the window_manager uses of tktoolsapp (size saved and
  restored), tekartik_app_flutter_full_screen and the kiosk apps.
