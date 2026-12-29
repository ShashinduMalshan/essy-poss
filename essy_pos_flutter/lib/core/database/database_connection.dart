import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:essy_pos_flutter/core/database/essy_pos_database.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Opens the persistent operational SQLite database on a background Dart isolate
/// (`NativeDatabase.createInBackground`) so database I/O never blocks UI rendering
/// on budget Android smartphones or desktop counters.
LazyDatabase openEssyDatabaseConnection(
    {Future<Directory> Function()? directoryResolver}) {
  return LazyDatabase(() async {
    final appDir =
        await (directoryResolver ?? getApplicationSupportDirectory)();
    await appDir.create(recursive: true);
    final dbFile = File(p.join(appDir.path, EssyPosDatabase.databaseFileName));
    return NativeDatabase.createInBackground(dbFile);
  });
}
