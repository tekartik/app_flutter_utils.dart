import 'package:idb_shim/idb_shim.dart';

/// Throws, no idb factory on this platform.
IdbFactory get idbFactory => _stub('idbFactory');

/// Throws, no idb factory on this platform.
IdbFactory getIdbFactory({String? packageName}) =>
    _stub('getIdbFactory($packageName)');

T _stub<T>(String message) {
  throw UnimplementedError(message);
}
