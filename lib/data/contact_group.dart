import 'contact.dart';
import 'package:flutter/cupertino.dart';
import 'dart:collection';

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
  ContactGroupsModel() : _listsNotifier = ValueNotifier(generateSeedData()), super();
  final ValueNotifier<List<ContactGroup>> _listsNotifier;

  ValueNotifier<List<ContactGroup>> get listsNotifier => _listsNotifier;

  List<ContactGroup> get lists => _listsNotifier.value;

  ContactGroup findContactList(int id) {
    return lists[id];
  }

  int _nextContactId() {
    int maxId = -1;
    for (final group in lists) {
      for (final c in group._contacts) {
        if (c.id > maxId) maxId = c.id;
      }
    }
    return maxId + 1;
  }

  Contact addContactToList({
    required int listId,
    required String firstName,
    String? middleName,
    required String lastName,
    String? suffix,
    String? phone,
    String? email,
  }) {
    final contact = Contact(
      id: _nextContactId(),
      firstName: firstName,
      middleName: middleName,
      lastName: lastName,
      suffix: suffix,
      phone: phone,
      email: email,
    );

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

  @override
  void dispose() {
    _listsNotifier.dispose();
    super.dispose();
  }
}
