import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/contact_group.dart';
import 'data/contact.dart';
import 'db/database_helper.dart';
import 'db/platform_db.dart';
import 'screens/adaptive_layout.dart';
import 'di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDI();
  await initPlatformDb();

  final dbHelper = sl<DatabaseHelper>();

  await dbHelper.seedDatabase(allContacts, generateSeedData());

  runApp(
    const ProviderScope(
      child: RolodexApp(),
    ),
  );
}

class RolodexApp extends StatelessWidget {
  const RolodexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Rolodex',
      theme: CupertinoThemeData(
        selectionHandleColor: CupertinoDynamicColor.withBrightness(
          color: Color(0xFFF9F9F9),
          darkColor: Color(0xFF1D1D1D),
        ),
      ),
      home: AdaptiveLayout(),
    );
  }
}
