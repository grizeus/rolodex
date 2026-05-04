import 'package:flutter_test/flutter_test.dart';
import 'package:rolodex/data/contact.dart';

void main() {
  group('Contact Model Tests', () {
    test('initials returns correct value for normal names', () {
      final contact = Contact(id: 1, firstName: 'John', lastName: 'Doe');
      expect(contact.initials, 'JD');
    });

    test('initials returns correct value for lowercase names', () {
      final contact = Contact(id: 1, firstName: 'john', lastName: 'doe');
      expect(contact.initials, 'JD');
    });

    test('initials handles empty first name', () {
      final contact = Contact(id: 1, firstName: '', lastName: 'Doe');
      expect(contact.initials, 'D');
    });

    test('initials handles empty last name', () {
      final contact = Contact(id: 1, firstName: 'John', lastName: '');
      expect(contact.initials, 'J');
    });

    test('initials handles both names empty', () {
      final contact = Contact(id: 1, firstName: '', lastName: '');
      expect(contact.initials, '');
    });

    test('toMap and fromMap are consistent', () {
      final contact = Contact(
        id: 1,
        firstName: 'John',
        middleName: 'Quincy',
        lastName: 'Adams',
        suffix: 'Jr.',
        phone: '123456789',
        email: 'john@adams.com',
        avatarUrl: 'https://avatar.com/john',
      );

      final map = contact.toMap();
      final fromMap = Contact.fromMap(map);

      expect(fromMap.id, contact.id);
      expect(fromMap.firstName, contact.firstName);
      expect(fromMap.middleName, contact.middleName);
      expect(fromMap.lastName, contact.lastName);
      expect(fromMap.suffix, contact.suffix);
      expect(fromMap.phone, contact.phone);
      expect(fromMap.email, contact.email);
      expect(fromMap.avatarUrl, contact.avatarUrl);
    });
  });
}
