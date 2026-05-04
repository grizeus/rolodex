import 'package:flutter_test/flutter_test.dart';
import 'package:rolodex/data/contact.dart';
import 'package:rolodex/data/contact_group.dart';

void main() {
  group('ContactGroup Tests', () {
    test('alphabetizedContacts groups correctly by last name initial', () {
      final contacts = [
        Contact(id: 1, firstName: 'Alice', lastName: 'Anderson'),
        Contact(id: 2, firstName: 'Bob', lastName: 'Brown'),
        Contact(id: 3, firstName: 'Charlie', lastName: 'Adams'),
      ];
      final group = ContactGroup(id: 1, label: 'Test', contacts: contacts);

      final alphabetized = group.alphabetizedContacts;

      expect(alphabetized.keys, containsAll(['A', 'B']));
      expect(alphabetized['A']!.length, 2);
      expect(alphabetized['B']!.length, 1);
    });

    test('alphabetizedContacts handles empty last names with #', () {
      final contacts = [
        Contact(id: 1, firstName: 'Alice', lastName: ''),
        Contact(id: 2, firstName: 'Bob', lastName: 'Brown'),
      ];
      final group = ContactGroup(id: 1, label: 'Test', contacts: contacts);

      final alphabetized = group.alphabetizedContacts;

      expect(alphabetized.keys, containsAll(['#', 'B']));
      expect(alphabetized['#']!.length, 1);
      expect(alphabetized['#']![0].firstName, 'Alice');
    });

    test('contacts are sorted within groups (by last name then first name)', () {
      final contacts = [
        Contact(id: 1, firstName: 'Zoe', lastName: 'Anderson'),
        Contact(id: 2, firstName: 'Alice', lastName: 'Anderson'),
        Contact(id: 3, firstName: 'Bob', lastName: 'Anderson'),
      ];
      final group = ContactGroup(id: 1, label: 'Test', contacts: contacts);

      final alphabetized = group.alphabetizedContacts;

      expect(alphabetized['A']![0].firstName, 'Alice');
      expect(alphabetized['A']![1].firstName, 'Bob');
      expect(alphabetized['A']![2].firstName, 'Zoe');
    });
  });
}
