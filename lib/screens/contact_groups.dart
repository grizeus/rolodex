import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rolodex/screens/contacts.dart';

import '../data/contact.dart';
import '../data/contact_group.dart';

class ContactGroupsPage extends ConsumerWidget {
  const ContactGroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ContactGroupsView(
      selectedListId: 0,
      onListSelected: (list) => Navigator.of(context).push(
        CupertinoPageRoute(
          title: list.title,
          builder: (context) => ContactListsPage(listId: list.id),
        ),
      ),
    );
  }
}

class _ContactGroupsView extends ConsumerWidget {
  const _ContactGroupsView({required this.onListSelected, this.selectedListId});

  final int? selectedListId;
  final Function(ContactGroup) onListSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            transitionBetweenRoutes: false,
            largeTitle: const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Addressbook',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 36),
              ),
            ),
          ),
          SliverFillRemaining(
            child: ref.watch(contactGroupsProvider).when(
                  data: (contactLists) {
                    const groupIcon = Icon(
                      CupertinoIcons.group,
                      weight: 900,
                      size: 32,
                    );

                    const pairIcon = Icon(
                      CupertinoIcons.person_2,
                      weight: 900,
                      size: 24,
                    );

                    return CupertinoListSection.insetGrouped(
                      header: const Text('Contacts'),
                      children: [
                        for (final ContactGroup contactList in contactLists)
                          CupertinoListTile(
                            leading: contactList.id == 0 ? groupIcon : pairIcon,
                            title: Text(contactList.label),
                            trailing:
                                _buildTrailing(contactList.contacts, context),
                            onTap: () => onListSelected(contactList),
                          ),
                      ],
                    );
                  },
                  loading:
                      () => const Center(child: CupertinoActivityIndicator()),
                  error: (err, stack) => Center(child: Text('Error: $err')),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrailing(List<Contact> contacts, BuildContext context) {
    final TextStyle style = CupertinoTheme.of(
      context,
    ).textTheme.textStyle.copyWith(color: CupertinoColors.systemGrey);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(contacts.length.toString(), style: style),
        const Icon(
          CupertinoIcons.forward,
          color: CupertinoColors.systemGrey3,
          size: 18,
        ),
      ],
    );
  }
}

class ContactGroupsSidebar extends ConsumerWidget {
  const ContactGroupsSidebar({
    super.key,
    required this.selectedListId,
    required this.onListSelected,
  });

  final int selectedListId;
  final Function(int) onListSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ContactGroupsView(
      selectedListId: selectedListId,
      onListSelected: (list) => onListSelected(list.id),
    );
  }
}
