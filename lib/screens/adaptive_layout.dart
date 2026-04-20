import 'package:flutter/cupertino.dart';
import 'package:rolodex/screens/contacts.dart';

import 'contact_groups.dart';

const largeScreenMinWidth = 600;

class AdaptiveLayout extends StatefulWidget {
  const AdaptiveLayout({super.key});

  @override
  State<AdaptiveLayout> createState() => _AdaptiveLayoutState();
}

class _AdaptiveLayoutState extends State<AdaptiveLayout> {
  int selectedListId = 0;

  void _onContactListSelected(int listId) {
    setState(() {
      selectedListId = listId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > largeScreenMinWidth;

        if (isLargeScreen) {
          return _buildLargeScreenLayout(); // temp
        } else {
          return const ContactListsPage(listId: 0);
        }
      },
    );
  }

  Widget _buildLargeScreenLayout() {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.extraLightBackgroundGray,
      child: SafeArea(
        child: Row(
          children: [
            const SizedBox(
              width: 320,
              child: Text(
                'Sidebar',
                style: TextStyle(color: CupertinoColors.placeholderText),
              ),
            ),
            Container(width: 1, color: CupertinoColors.separator),
            const Expanded(
              child: Text(
                'Details',
                style: TextStyle(color: CupertinoColors.placeholderText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
