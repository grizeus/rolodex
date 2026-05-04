import 'package:get_it/get_it.dart';
import 'db/database_helper.dart';

final sl = GetIt.instance; // Service Locator

Future<void> initDI() async {
  // Database
  sl.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper.instance);
}

