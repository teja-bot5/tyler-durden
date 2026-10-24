import 'dart:io';

import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'database.dart';

/// Opens the on-device database in the app documents directory.
Future<AppDatabase> openAppDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  return AppDatabase(
    NativeDatabase.createInBackground(
      File('${dir.path}${Platform.pathSeparator}tyler.sqlite'),
    ),
  );
}
