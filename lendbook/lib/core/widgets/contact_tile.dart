import 'package:flutter/material.dart';

import '../models/contact.dart';
import 'contact_avatar.dart';
class ContactTile extends StatelessWidget {
  final Contact contact;
  final String subtitle;
  final bool warning;
  final VoidCallback? onTap;

  const ContactTile({
    super.key,
    required this.contact,
    required this.subtitle,
    this.warning = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      leading: ContactAvatar(contact: contact),
      title: Text(contact.name),
      subtitle: Text(
        subtitle,
        style: warning ? TextStyle(color: scheme.error) : null,
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}