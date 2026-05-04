import 'dart:io' show File, FileMode;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class FileLogOutput extends LogOutput {
  FileLogOutput({required this.file});

  final File file;

  @override
  void output(OutputEvent event) {
    for (var line in event.lines) {
      file.writeAsStringSync('$line\n', mode: FileMode.append);
    }
  }
}

class LoggerService {
  late Logger _logger;
  File? _logFile;

  Future<void> init() async {
    final outputs = <LogOutput>[ConsoleOutput()];

    if (!kIsWeb) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final logPath = p.join(directory.path, 'app_logs.txt');
        _logFile = File(logPath);

        if (!await _logFile!.exists()) {
          await _logFile!.create();
        }
        outputs.add(FileLogOutput(file: _logFile!));
      } catch (e) {
        // Fallback if file logging fails
        debugPrint('Failed to initialize file logger: $e');
      }
    }

    _logger = Logger(
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 8,
        lineLength: 120,
        colors: !kIsWeb, // Colors can be messy in some browser consoles
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.dateAndTime,
      ),
      output: MultiOutput(outputs),
    );
  }

  void d(String message) => _logger.d(message);
  void i(String message) => _logger.i(message);
  void w(String message) => _logger.w(message);
  void e(String message, [dynamic error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);

  String get logFilePath => _logFile?.path ?? 'No log file on web';
}
