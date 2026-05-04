import 'package:get_it/get_it.dart';
import 'db/database_helper.dart';
import 'services/logger_service.dart';
import 'services/image_service.dart';

final sl = GetIt.instance; // Service Locator

Future<void> initDI() async {
  // Logger
  final loggerService = LoggerService();
  await loggerService.init();
  sl.registerSingleton<LoggerService>(loggerService);

  // Image Service
  sl.registerLazySingleton<ImageService>(() => ImageService());

  // Database
  sl.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper.instance);
}

