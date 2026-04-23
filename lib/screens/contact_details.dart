import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../data/contact.dart';

class ContactDetailsPage extends StatelessWidget {
  const ContactDetailsPage({super.key, required this.contactId});

  final int contactId;

  Contact _findContact() {
    return allContacts.firstWhere(
      (c) => c.id == contactId,
      orElse: () => Contact(id: contactId, firstName: 'Unknown', lastName: ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contact = _findContact();

    final String fullName = [
      contact.firstName,
      if (contact.middleName != null && contact.middleName!.isNotEmpty)
        contact.middleName!,
      contact.lastName,
      if (contact.suffix != null && contact.suffix!.isNotEmpty) contact.suffix!,
    ].join(' ');

    final textStyle = CupertinoTheme.of(context).textTheme.textStyle;
    final grey = CupertinoColors.systemGrey.resolveFrom(context);

    return CupertinoPageScaffold(
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(largeTitle: Text('')),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Align(
                        alignment: Alignment.center,
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: CupertinoColors.systemGrey,
                          child: Text(
                            '${contact.firstName[0].toUpperCase()}${contact.lastName[0].toUpperCase()}',
                            style: textStyle.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        fullName,
                        style: textStyle.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(CupertinoIcons.phone),
                        const SizedBox(width: 8),
                        if (contact.phone != null)
                          Text(contact.phone!, style: textStyle)
                        else
                          Text(
                            'No phone',
                            style: textStyle.copyWith(color: grey),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(CupertinoIcons.envelope),
                        const SizedBox(width: 8),
                        if (contact.email != null)
                          Text(contact.email!, style: textStyle)
                        else
                          Text(
                            'No email',
                            style: textStyle.copyWith(color: grey),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
