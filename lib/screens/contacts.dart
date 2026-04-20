import 'package:flutter/cupertino.dart';

import '../data/contact_group.dart';
import '../main.dart';
import '../data/contact.dart';

class ContactListsPage extends StatelessWidget {
  const ContactListsPage({super.key, required this.listId});

  final int listId;

  @override
  Widget build(BuildContext context) {
    return _ContactListView(listId: listId);
  }
}

class _ContactListView extends StatefulWidget {
  const _ContactListView({
    required this.listId,
    this.automaticallyImplyLeading = true,
  });

  final int listId;
  final bool automaticallyImplyLeading;

  @override
  State<_ContactListView> createState() => _ContactListViewState();
}

class _ContactListViewState extends State<_ContactListView> {
  String _query = '';

  AlphabetizedContactMap _alphabetize(Iterable<Contact> contacts) {
    final AlphabetizedContactMap contactsMap = AlphabetizedContactMap();
    for (final Contact contact in contacts) {
      final String lastInitial = contact.lastName[0].toUpperCase();
      if (contactsMap.containsKey(lastInitial)) {
        contactsMap[lastInitial]!.add(contact);
      } else {
        contactsMap[lastInitial] = [contact];
      }
    }
    return contactsMap;
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: ValueListenableBuilder<List<ContactGroup>>(
        valueListenable: contactGroupsModel.listsNotifier,
        builder: (context, contactGroups, child) {
          final ContactGroup contactList = contactGroupsModel.findContactList(
            widget.listId,
          );

          final Iterable<Contact> base = _query.isEmpty
              ? contactList.contacts
              : contactList.contacts.where((c) {
                  final name = (
                    '${c.firstName} ${c.middleName ?? ''} ${c.lastName} ${c.suffix ?? ''}'
                  ).toLowerCase();
                  return name.contains(_query.toLowerCase());
                });

          final AlphabetizedContactMap contacts = _alphabetize(base);

          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar.search(
                largeTitle: Text(contactList.title),
                automaticallyImplyLeading: widget.automaticallyImplyLeading,
                searchField: CupertinoSearchTextField(
                  onChanged: (value) => setState(() => _query = value.trim()),
                  suffixIcon: const Icon(CupertinoIcons.mic_fill),
                  suffixMode: OverlayVisibilityMode.always,
                ),
              ),
              SliverList.list(
                children: [
                  const SizedBox(height: 20),
                  ...contacts.keys.map(
                    (initial) => ContactListSection(
                      lastInitial: initial,
                      contacts: contacts[initial]!,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class ContactListSection extends StatelessWidget {
  const ContactListSection({
    super.key,
    required this.lastInitial,
    required this.contacts,
  });

  final String lastInitial;
  final List<Contact> contacts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
      child: Column(
        children: [
          const SizedBox(height: 15),
          Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Text(
              lastInitial,
              style: TextStyle(
                color: CupertinoColors.systemGrey,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          CupertinoListSection(
            backgroundColor: CupertinoColors.systemBackground,
            dividerMargin: 0,
            additionalDividerMargin: 0,
            topMargin: 5,
            children: [
              for (final Contact contact in contacts)
                CupertinoListTile(
                  title: Text('${contact.firstName} ${contact.lastName}'),
                  padding: const EdgeInsets.fromLTRB(4, 0, 0, 0),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ContactListDetail extends StatelessWidget {
  const ContactListDetail({super.key, required this.listId});

  final int listId;

  @override
  Widget build(BuildContext context) {
    return _ContactListView(listId: listId, automaticallyImplyLeading: false);
  }
}
