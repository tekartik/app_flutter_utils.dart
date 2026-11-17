import 'package:fs_shim/fs_browser.dart' show fileSystemWeb;
import 'package:fs_shim/fs_idb.dart';
import 'package:tekartik_app_flutter_fs/src/fs.dart';

FileSystem? _fs;

/// Get the application file system: fs_shim [fileSystemWeb] (IndexedDB
/// `lfs.db`, 256 KiB pages since fs_shim 2.8.0; the files written before in
/// one record stay readable and get pages on their next write).
FileSystem get fs => _fs ??= fileSystemWeb;

/// Package name ignored for indexed_db, we are already in a sandbox
Future<Directory> getApplicationDocumentsDirectory({
  String? packageName,
}) async {
  return getFsApplicationDocumentsDirectory(fs);
}

/// Get the application support directory
Future<Directory> getApplicationSupportDirectory() async {
  return getFsApplicationSupportDirectory(fs);
}
