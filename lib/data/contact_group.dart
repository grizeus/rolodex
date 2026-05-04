import 'contact.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:collection';
import '../db/database_helper.dart';
import '../di.dart';
import '../services/logger_service.dart';
import 'error_notifier.dart';

typedef AlphabetizedContactMap = SplayTreeMap<String, List<Contact>>;

void _sortContacts(List<Contact> contacts) {
  contacts.sort((a, b) {
    final int checkLastName = a.lastName.compareTo(b.lastName);
    if (checkLastName != 0) {
      return checkLastName;
    }
    final int checkFirstName = a.firstName.compareTo(b.firstName);
    if (checkFirstName != 0) {
      return checkFirstName;
    }
    if (a.middleName != null && b.middleName != null) {
      final int checkMiddleName = a.middleName!.compareTo(b.middleName!);
      if (checkMiddleName != 0) {
        return checkMiddleName;
      }
    } else if (a.middleName != null || b.middleName != null) {
      return a.middleName != null ? 1 : -1;
    }

    return a.id.compareTo(b.id);
  });
}

class ContactGroup {
  factory ContactGroup({
    required int id,
    required String label,
    bool permanent = false,
    String? title,
    List<Contact>? contacts,
  }) {
    final contactsCopy = contacts ?? <Contact>[];
    _sortContacts(contactsCopy);
    return ContactGroup._internal(
      id: id,
      label: label,
      permanent: permanent,
      title: title,
      contacts: contactsCopy,
    );
  }

  ContactGroup._internal({
    required this.id,
    required this.label,
    this.permanent = false,
    String? title,
    List<Contact>? contacts,
  }) : title = title ?? label,
       _contacts = contacts ?? <Contact>[];

  final int id;
  final String label;
  final bool permanent;
  final String title;
  final List<Contact> _contacts;

  List<Contact> get contacts => _contacts;

  AlphabetizedContactMap get alphabetizedContacts {
    final AlphabetizedContactMap contactsMap = AlphabetizedContactMap();
    for (final Contact contact in _contacts) {
      final String lastInitial = contact.lastName.isNotEmpty 
          ? contact.lastName[0].toUpperCase()
          : '#';
      if (contactsMap.containsKey(lastInitial)) {
        contactsMap[lastInitial]!.add(contact);
      } else {
        contactsMap[lastInitial] = [contact];
      }
    }
    return contactsMap;
  }
}

final allPhone = ContactGroup(
  id: 0,
  permanent: true,
  label: 'iPhone',
  title: 'All contacts',
  contacts: allContacts.toList(),
);

final friends = ContactGroup(
  id: 1,
  label: 'Friends',
  contacts: [allContacts.elementAt(3)],
);

final work = ContactGroup(id: 2, label: 'Work');

List<ContactGroup> generateSeedData() {
  return [allPhone, friends, work];
}

class ContactGroupsNotifier extends AsyncNotifier<List<ContactGroup>> {
  @override
  Future<List<ContactGroup>> build() async {
    final dbHelper = sl<DatabaseHelper>();
    final dbContacts = await dbHelper.getAllContacts();
    final memberships = await dbHelper.getGroupMemberships();

    final lists = [
      ContactGroup(
        id: 0,
        permanent: true,
        label: 'iPhone',
        title: 'All contacts',
      ),
      ContactGroup(id: 1, label: 'Friends'),
      ContactGroup(id: 2, label: 'Work'),
    ];

    final contactById = {for (final c in dbContacts) c.id: c};

    for (final group in lists) {
      if (group.id == 0) {
        group._contacts.addAll(dbContacts);
      } else {
        final ids = memberships[group.id] ?? [];
        for (final id in ids) {
          final contact = contactById[id];
          if (contact != null) group._contacts.add(contact);
        }
      }
      _sortContacts(group._contacts);
    }
    return lists;
  }

  Future<Contact?> addContactToList({
    required int listId,
    required String firstName,
    String? middleName,
    required String lastName,
    String? suffix,
    String? phone,
    String? email,
    String? avatarUrl,
  }) async {
    try {
      final contactToInsert = Contact(
        id: 0,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        suffix: suffix,
        phone: phone,
        email: email,
        avatarUrl: avatarUrl,
      );

      final newId = await sl<DatabaseHelper>().insertContact(contactToInsert);

      final contact = Contact(
        id: newId,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        suffix: suffix,
        phone: phone,
        email: email,
        avatarUrl: avatarUrl,
      );

      if (listId != 0) {
        await sl<DatabaseHelper>().insertGroupMembership(listId, newId);
      }

      final currentLists = state.value!;
      final target = currentLists.firstWhere((l) => l.id == listId);
      target._contacts.add(contact);
      _sortContacts(target._contacts);

      if (listId != 0) {
        final allList = currentLists.firstWhere((l) => l.id == 0);
        allList._contacts.add(contact);
        _sortContacts(allList._contacts);
      }

      state = AsyncData(List.from(currentLists));
      return contact;
    } catch (e, stack) {
      sl<LoggerService>().e('Failed to add contact', e, stack);
      ref.read(uiErrorProvider.notifier).showError(
        'Failed to add contact: $e',
        title: 'Database Error',
      );
      return null;
    }
  }

  Future<void> deleteContact(int contactId) async {
    try {
      await sl<DatabaseHelper>().deleteContact(contactId);
      final currentLists = state.value!;
      for (final group in currentLists) {
        group._contacts.removeWhere((c) => c.id == contactId);
      }
      state = AsyncData(List.from(currentLists));
    } catch (e, stack) {
      sl<LoggerService>().e('Failed to delete contact', e, stack);
      ref.read(uiErrorProvider.notifier).showError(
        'Failed to delete contact: $e',
        title: 'Database Error',
      );
    }
  }

  Future<void> updateContact(Contact updatedContact) async {
    try {
      await sl<DatabaseHelper>().updateContact(updatedContact);
      final currentLists = state.value!;
      for (final group in currentLists) {
        final index =
            group._contacts.indexWhere((c) => c.id == updatedContact.id);
        if (index != -1) {
          group._contacts[index] = updatedContact;
          _sortContacts(group._contacts);
        }
      }
      state = AsyncData(List.from(currentLists));
    } catch (e, stack) {
      sl<LoggerService>().e('Failed to update contact', e, stack);
      ref.read(uiErrorProvider.notifier).showError(
        'Failed to update contact: $e',
        title: 'Database Error',
      );
    }
  }
}

final contactGroupsProvider =
    AsyncNotifierProvider<ContactGroupsNotifier, List<ContactGroup>>(
      () => ContactGroupsNotifier(),
    );
