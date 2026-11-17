@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fs_shim/fs_idb.dart' show FileSystemIdbExt;
import 'package:tekartik_app_flutter_fs/fs.dart';

void main() {
  test('fs is fileSystemWeb, 256 KiB pages', () async {
    expect(fs, same(fileSystemWeb));
    expect(fs.idbOptions.pageSize, 256 * 1024);
    var dir = await fs.getApplicationSupportDirectory();
    var file = fs.file(fs.path.join(dir.path, 'app_fs_web_test.txt'));
    await dir.create(recursive: true);
    await file.writeAsString('hello');
    expect(await file.readAsString(), 'hello');
    await file.delete();
  });
}
