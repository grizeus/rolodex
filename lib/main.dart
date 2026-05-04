import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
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
  final model = sl<ContactGroupsModel>();

  await dbHelper.seedDatabase(allContacts, generateSeedData());
  final dbContacts = await dbHelper.getAllContacts();
  final memberships = await dbHelper.getGroupMemberships();
  print(
    'Startup: Loaded ${dbContacts.length} contacts and ${memberships.length} group membership entries.',
  );
  model.initializeFromDb(dbContacts, memberships);

  runApp(const RolodexApp());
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
