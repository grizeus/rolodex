import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/contact.dart';
import '../data/contact_group.dart';
import '../di.dart';
import '../services/image_service.dart';

class ContactDetailsPage extends ConsumerStatefulWidget {
  const ContactDetailsPage({super.key, required this.contactId});

  final int contactId;

  @override
  ConsumerState<ContactDetailsPage> createState() => _ContactDetailsPageState();
}

class _ContactDetailsPageState extends ConsumerState<ContactDetailsPage> {
  late Contact _contact;
  bool _isEditing = false;

  late final TextEditingController _firstNameController;
  late final TextEditingController _middleNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _avatarUrlController;

  final _imageService = sl<ImageService>();

  Contact _findContact(int id) {
    final groups = ref.read(contactGroupsProvider).value ?? [];
    final allContactsGroup = groups.firstWhere(
      (g) => g.id == 0,
      orElse: () => ContactGroup(id: 0, label: 'All'),
    );
    return allContactsGroup.contacts.firstWhere(
      (c) => c.id == id,
      orElse: () => Contact(id: id, firstName: 'Unknown', lastName: ''),
    );
  }

  @override
  void initState() {
    super.initState();
    _contact = _findContact(widget.contactId);
    _firstNameController = TextEditingController(text: _contact.firstName);
    _middleNameController =
        TextEditingController(text: _contact.middleName ?? '');
    _lastNameController = TextEditingController(text: _contact.lastName);
    _phoneController = TextEditingController(text: _contact.phone ?? '');
    _emailController = TextEditingController(text: _contact.email ?? '');
    _avatarUrlController =
        TextEditingController(text: _contact.avatarUrl ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final path = await _imageService.pickAndSaveImage();
    if (path != null) {
      setState(() {
        _avatarUrlController.text = path;
      });
    }
  }

  ImageProvider? _getAvatarImage(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return null;
    if (avatarUrl.startsWith('http')) {
      return NetworkImage(avatarUrl);
    }
    return FileImage(File(avatarUrl));
  }

  Future<void> _toggleEdit() async {
    if (_isEditing) {
      final newFirst = _firstNameController.text.trim();
      final newMiddle = _middleNameController.text.trim();
      final newLast = _lastNameController.text.trim();

      final updatedContact = Contact(
        id: _contact.id,
        firstName: newFirst.isNotEmpty ? newFirst : _contact.firstName,
        middleName: newMiddle.isEmpty ? null : newMiddle,
        lastName: newLast.isNotEmpty ? newLast : _contact.lastName,
        suffix: _contact.suffix,
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        avatarUrl: _avatarUrlController.text.trim().isEmpty
            ? null
            : _avatarUrlController.text.trim(),
      );

      await ref.read(contactGroupsProvider.notifier).updateContact(updatedContact);

      setState(() {
        _contact = updatedContact;
        _isEditing = false;
      });
    } else {
      setState(() {
        _isEditing = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final contact = _contact;

    final String displayFirst = _isEditing
        ? _firstNameController.text
        : contact.firstName;
    final String displayLast = _isEditing
        ? _lastNameController.text
        : contact.lastName;
    final String? displayMiddle = _isEditing
        ? _middleNameController.text
        : contact.middleName;
    final String? displaySuffix = contact.suffix;

    final String fullName = [
      displayFirst,
      if (displayMiddle != null && displayMiddle.isNotEmpty) displayMiddle,
      displayLast,
      if (displaySuffix != null && displaySuffix.isNotEmpty) displaySuffix,
    ].join(' ').trim();

    final textStyle = CupertinoTheme.of(context).textTheme.textStyle;
    final grey = CupertinoColors.systemGrey.resolveFrom(context);
    
    final String firstInitial = displayFirst.isNotEmpty ? displayFirst[0] : '';
    final String lastInitial = displayLast.isNotEmpty ? displayLast[0] : '';
    final String initials = (firstInitial + lastInitial).toUpperCase();

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        heroTag: 'contact-details-nav-${widget.contactId}',
        transitionBetweenRoutes: false,
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _toggleEdit,
          child: Text(_isEditing ? 'Done' : 'Edit'),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    CupertinoColors.systemGrey4,
                    CupertinoColors.systemGrey,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey.resolveFrom(context),
                        shape: BoxShape.circle,
                        image: (_isEditing
                                ? _avatarUrlController.text.isNotEmpty
                                : (contact.avatarUrl != null &&
                                    contact.avatarUrl!.isNotEmpty))
                            ? DecorationImage(
                                image: _getAvatarImage(
                                  _isEditing
                                      ? _avatarUrlController.text
                                      : contact.avatarUrl,
                                )!,
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: (_isEditing
                                  ? _avatarUrlController.text.isEmpty
                                  : (contact.avatarUrl == null ||
                                      contact.avatarUrl!.isEmpty))
                          ? Center(
                              child: Text(
                                initials,
                                style: textStyle.copyWith(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 36,
                                  color: CupertinoColors.white,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                  if (_isEditing)
                    CupertinoButton(
                      onPressed: _pickImage,
                      child: const Text('Change Photo'),
                    ),
                  const SizedBox(height: 16),
                  if (!_isEditing)
                    Column(
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            fullName,
                            style: textStyle.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildActionButton(
                              context,
                              CupertinoIcons.chat_bubble_fill,
                              'message',
                            ),
                            const SizedBox(width: 16),
                            _buildActionButton(
                              context,
                              CupertinoIcons.phone_fill,
                              'call',
                            ),
                            const SizedBox(width: 16),
                            _buildActionButton(
                              context,
                              CupertinoIcons.video_camera_solid,
                              'video',
                            ),
                            const SizedBox(width: 16),
                            _buildActionButton(
                              context,
                              CupertinoIcons.envelope_fill,
                              'mail',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                ],
              ),
            ),
            if (_isEditing)
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    controller: _firstNameController,
                    prefix: const Text('First Name'),
                    placeholder: 'Required',
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _middleNameController,
                    prefix: const Text('Middle Name'),
                    placeholder: 'Optional',
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _lastNameController,
                    prefix: const Text('Last Name'),
                    placeholder: 'Required',
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            if (_isEditing)
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    controller: _phoneController,
                    prefix: const Text('Phone'),
                    placeholder: 'add phone',
                    keyboardType: TextInputType.phone,
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _emailController,
                    prefix: const Text('Email'),
                    placeholder: 'add email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _avatarUrlController,
                    prefix: const Text('Avatar URL'),
                    placeholder: 'https://...',
                    keyboardType: TextInputType.url,
                  ),
                ],
              ),
            if (!_isEditing)
              CupertinoListSection.insetGrouped(
                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: CupertinoListTile(
                      title: const Text('phone'),
                      subtitle: Text(
                        (contact.phone != null && contact.phone!.isNotEmpty)
                            ? contact.phone!
                            : 'No phone',
                        style: textStyle.copyWith(
                          color:
                              (contact.phone != null &&
                                  contact.phone!.isNotEmpty)
                              ? CupertinoColors.activeBlue
                              : grey,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: CupertinoListTile(
                      title: const Text('email'),
                      subtitle: Text(
                        (contact.email != null && contact.email!.isNotEmpty)
                            ? contact.email!
                            : 'No email',
                        style: textStyle.copyWith(
                          color:
                              (contact.email != null &&
                                  contact.email!.isNotEmpty)
                              ? CupertinoColors.activeBlue
                              : grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            if (!_isEditing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 20),
                child: CupertinoButton(
                  color: CupertinoColors.systemBackground.resolveFrom(context),
                  child: const Text(
                    'Delete Contact',
                    style: TextStyle(color: CupertinoColors.destructiveRed),
                  ),
                  onPressed: () => _showDeleteConfirmation(context),
                ),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Delete Contact'),
        message: const Text('Are you sure you want to delete this contact?'),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              final navigator = Navigator.of(context);
              await ref
                  .read(contactGroupsProvider.notifier)
                  .deleteContact(_contact.id);
              navigator.pop(); // pop action sheet
              navigator.pop(); // pop details page
            },
            child: const Text('Delete'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey5.resolveFrom(context),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              color: CupertinoColors.activeBlue.resolveFrom(context),
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
            fontSize: 11,
            color: CupertinoColors.activeBlue.resolveFrom(context),
          ),
        ),
      ],
    );
  }
}
