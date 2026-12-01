@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_flutter_window/app_launch_at_login.dart';

void main() {
  test('no start at login under flutter test', () {
    // Never touched by the tests (the native library is not even loaded):
    // app_launch_at_login_test_manual.dart checks the native one.
    expect(
      appLaunchAtLoginCreate(
        id: 'com.tekartik.app_window_test',
        displayName: 'App window test',
      ),
      isNull,
    );
  });
}
