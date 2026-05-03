import 'contact.dart';
import 'package:flutter/cupertino.dart';
import 'dart:collection';
import '../db/database_helper.dart';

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
      final String lastInitial = contact.lastName[0].toUpperCase();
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

class ContactGroupsModel extends ChangeNotifier {
  ContactGroupsModel()
    : _listsNotifier = ValueNotifier([
        ContactGroup(
          id: 0,
          permanent: true,
          label: 'iPhone',
          title: 'All contacts',
          contacts: [],
        ),
        ContactGroup(id: 1, label: 'Friends', contacts: []),
        ContactGroup(id: 2, label: 'Work', contacts: []),
      ]),
      super();
  final ValueNotifier<List<ContactGroup>> _listsNotifier;

  ValueNotifier<List<ContactGroup>> get listsNotifier => _listsNotifier;

  List<ContactGroup> get lists => _listsNotifier.value;

  ContactGroup findContactList(int id) {
    return lists[id];
  }

 

  void initializeFromDb(
    List<Contact> dbContacts,
    Map<int, List<int>> memberships,
  ) {
    final contactById = {for (final c in dbContacts) c.id: c};

    for (final group in lists) {
      group._contacts.clear();
      if (group.id == 0) {
        // add everything to all contacts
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

    _listsNotifier.notifyListeners();
  }

  Future<Contact> addContactToList({
    required int listId,
    required String firstName,
    String? middleName,
    required String lastName,
    String? suffix,
    String? phone,
    String? email,
    String? avatarUrl,
  }) async {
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

    final newId = await DatabaseHelper.instance.insertContact(contactToInsert);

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
      await DatabaseHelper.instance.insertGroupMembership(listId, newId);
    }

    final target = findContactList(listId);
    target._contacts.add(contact);
    _sortContacts(target._contacts);

    if (listId != 0) {
      final allList = findContactList(0);
      allList._contacts.add(contact);
      _sortContacts(allList._contacts);
    }

    _listsNotifier.notifyListeners();
    return contact;
  }

  Future<void> deleteContact(int contactId) async {
    await DatabaseHelper.instance.deleteContact(contactId);
    for (final group in lists) {
      group._contacts.removeWhere((c) => c.id == contactId);
    }
    _listsNotifier.notifyListeners();
  }

  Future<void> updateContact(Contact updatedContact) async {
    await DatabaseHelper.instance.updateContact(updatedContact);
    for (final group in lists) {
      final index = group._contacts.indexWhere(
        (c) => c.id == updatedContact.id,
      );
      if (index != -1) {
        group._contacts[index] = updatedContact;
        _sortContacts(group._contacts);
      }
    }
    _listsNotifier.notifyListeners();
  }

  @override
  void dispose() {
    _listsNotifier.dispose();
    super.dispose();
  }
}
