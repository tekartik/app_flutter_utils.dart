import 'package:idb_shim/idb_shim.dart';

/// The browser IndexedDB factory.
IdbFactory get idbFactory => idbFactoryNative;

/// Returns [idbFactory], [packageName] is ignored.
IdbFactory getIdbFactory({String? packageName}) => idbFactory;
