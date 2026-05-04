import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/error_notifier.dart';

import 'contacts.dart';
import 'contact_groups.dart';

const largeScreenMinWidth = 600;

class AdaptiveLayout extends ConsumerStatefulWidget {
  const AdaptiveLayout({super.key});

  @override
  ConsumerState<AdaptiveLayout> createState() => _AdaptiveLayoutState();
}

class _AdaptiveLayoutState extends ConsumerState<AdaptiveLayout> {
  int selectedListId = 0;

  void _onContactListSelected(int listId) {
    setState(() {
      selectedListId = listId;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen for global errors
    ref.listen<UIError?>(uiErrorProvider, (previous, next) {
      if (next != null) {
        _showErrorDialog(context, next);
      }
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > largeScreenMinWidth;

        if (isLargeScreen) {
          return _buildLargeScreenLayout();
        } else {
          return const ContactGroupsPage();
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
            SizedBox(
              width: 320,
              child: ContactGroupsSidebar(
                selectedListId: selectedListId,
                onListSelected: _onContactListSelected,
              ),
            ),
            Container(width: 1, color: CupertinoColors.separator),
            Expanded(child: ContactListDetail(listId: selectedListId)),
          ],
        ),
      ),
    );
  }

  void _showErrorDialog(BuildContext context, UIError error) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(error.title ?? 'Error'),
        content: Text(error.message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () {
              ref.read(uiErrorProvider.notifier).clearError();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
