import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/app_di.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void useTestDependencies() {
  setUp(() => initAppDependencies(inMemoryDatabasePath));
  tearDown(resetAppDependencies);
}
