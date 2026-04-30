import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'data/contact_group.dart';
import 'data/contact.dart';
import 'db/database_helper.dart';
import 'db/platform_db.dart';
import 'screens/adaptive_layout.dart';

final contactGroupsModel = ContactGroupsModel();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initPlatformDb();

  await DatabaseHelper.instance.seedDatabase(allContacts, generateSeedData());
  final dbContacts = await DatabaseHelper.instance.getAllContacts();
  final memberships = await DatabaseHelper.instance.getGroupMemberships();
  print('Startup: Loaded ${dbContacts.length} contacts and ${memberships.length} group membership entries.');
  contactGroupsModel.initializeFromDb(dbContacts, memberships);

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
