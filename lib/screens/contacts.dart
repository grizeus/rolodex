import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/contact_group.dart';
import '../data/contact.dart';
import 'contact_details.dart';

class ContactListsPage extends ConsumerWidget {
  const ContactListsPage({super.key, required this.listId});

  final int listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ContactListView(listId: listId);
  }
}

class _ContactListView extends ConsumerStatefulWidget {
  const _ContactListView({
    required this.listId,
    this.automaticallyImplyLeading = true,
  });

  final int listId;
  final bool automaticallyImplyLeading;

  @override
  ConsumerState<_ContactListView> createState() => _ContactListViewState();
}

class _ContactListViewState extends ConsumerState<_ContactListView> {
  String _query = '';
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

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

  void _showAddContactDialog() {
    _firstNameController.clear();
    _lastNameController.clear();

    bool hasTriedSubmit = false;
    final FocusNode firstNameFocus = FocusNode();
    final FocusNode lastNameFocus = FocusNode();

    showCupertinoDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final firstEmpty = _firstNameController.text.isEmpty;
            final lastEmpty = _lastNameController.text.isEmpty;

            void handleAdd() {
              if (!firstEmpty && !lastEmpty) {
                _submitNewContact();
              } else {
                HapticFeedback.lightImpact();
                setDialogState(() {
                  hasTriedSubmit = true;
                });
                if (firstEmpty) {
                  firstNameFocus.requestFocus();
                } else {
                  lastNameFocus.requestFocus();
                }
              }
            }

            return CupertinoAlertDialog(
              title: const Text('New Contact'),
              insetAnimationCurve: Curves.bounceOut,
              content: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    decoration: hasTriedSubmit && firstEmpty
                        ? BoxDecoration(
                            border: Border.all(
                              color: CupertinoColors.systemRed.resolveFrom(
                                context,
                              ),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(5),
                          )
                        : null,
                    child: CupertinoTextField(
                      controller: _firstNameController,
                      placeholder: 'First name',
                      autofocus: true,
                      onChanged: (_) => setDialogState(() {}),
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  if (hasTriedSubmit && firstEmpty)
                    Align(
                      alignment: AlignmentGeometry.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: 4.0, left: 4.0),
                        child: Text(
                          'First name is required',
                          style: TextStyle(
                            color: CupertinoColors.systemRed.resolveFrom(
                              context,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: hasTriedSubmit && lastEmpty
                        ? BoxDecoration(
                            border: Border.all(
                              color: CupertinoColors.systemRed.resolveFrom(
                                context,
                              ),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(5),
                          )
                        : null,
                    child: CupertinoTextField(
                      controller: _lastNameController,
                      placeholder: 'Last name',
                      onChanged: (_) => setDialogState(() {}),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submitNewContact(),
                    ),
                  ),
                  if (hasTriedSubmit && lastEmpty)
                    Align(
                      alignment: AlignmentGeometry.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: 4.0, left: 4.0),
                        child: Text(
                          'Last name is required',
                          style: TextStyle(
                            color: CupertinoColors.systemRed.resolveFrom(
                              context,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              actions: [
                CupertinoDialogAction(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: handleAdd,
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _submitNewContact() async {
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();

    final navigator = Navigator.of(context);

    await ref.read(contactGroupsProvider.notifier).addContactToList(
      listId: widget.listId,
      firstName: first,
      lastName: last,
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final contactGroupsAsync = ref.watch(contactGroupsProvider);

    return CupertinoPageScaffold(
      child: contactGroupsAsync.when(
        data: (contactGroups) {
          final contactList =
              contactGroups.firstWhere((l) => l.id == widget.listId);

          final Iterable<Contact> base = _query.isEmpty
              ? contactList.contacts
              : contactList.contacts.where((c) {
                  final name =
                      ('${c.firstName} ${c.middleName ?? ''} ${c.lastName} ${c.suffix ?? ''}')
                          .toLowerCase();
                  final phone = (c.phone ?? '').toLowerCase();
                  final email = (c.email ?? '').toLowerCase();
                  final q = _query.toLowerCase();
                  return name.contains(q) ||
                      phone.contains(q) ||
                      email.contains(q);
                });

          final AlphabetizedContactMap contacts = _alphabetize(base);

          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar.search(
                transitionBetweenRoutes: false,
                largeTitle: Text(contactList.title),
                automaticallyImplyLeading: widget.automaticallyImplyLeading,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _showAddContactDialog,
                  child: const Icon(CupertinoIcons.add),
                ),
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
        loading: () => const Center(child: CupertinoActivityIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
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
                  leading: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey.resolveFrom(context),
                      shape: BoxShape.circle,
                      image: (contact.avatarUrl != null &&
                              contact.avatarUrl!.isNotEmpty)
                          ? DecorationImage(
                              image: contact.avatarUrl!.startsWith('http')
                                  ? NetworkImage(contact.avatarUrl!)
                                  : FileImage(File(contact.avatarUrl!)) as ImageProvider,
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: (contact.avatarUrl == null ||
                            contact.avatarUrl!.isEmpty)
                        ? Center(
                            child: Text(
                              (contact.firstName[0] + contact.lastName[0])
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: CupertinoColors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        : null,
                  ),
                  title: Text('${contact.firstName} ${contact.lastName}'),
                  padding: const EdgeInsets.fromLTRB(4, 0, 0, 0),
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (context) => ContactDetailsPage(contactId: contact.id),
                    ),
                  ),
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
