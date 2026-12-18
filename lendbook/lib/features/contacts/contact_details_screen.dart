import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/contact.dart';
import '../../core/models/loan.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/widgets/contact_avatar.dart';
import '../../core/widgets/loan_tile.dart';
import '../loans/bloc/loans_bloc.dart';
import '../loans/loan_details_screen.dart';
import '../loans/loan_form_screen.dart';
import 'bloc/contacts_bloc.dart';
import 'contact_form_screen.dart';

class ContactDetailsScreen extends StatelessWidget {
  final String contactId;

  const ContactDetailsScreen({super.key, required this.contactId});

  Future<void> _confirmDelete(
    BuildContext context,
    Contact contact,
    List<Loan> contactLoans,
  ) async {
    if (contactLoans.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Спершу видаліть позики, пов'язані з цим контактом"),
          ),
        );
      return;
    }

    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.person_remove_outlined, color: scheme.error),
        title: const Text('Видалити контакт?'),
        content: Text('Контакт «${contact.name}» буде видалено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Видалити', style: TextStyle(color: scheme.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final bloc = context.read<ContactsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    bloc.add(ContactDeleted(contact.id));

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Контакт «${contact.name}» видалено'),
          action: SnackBarAction(
            label: 'Скасувати',
            onPressed: () => bloc.add(ContactAdded(contact)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final contactsState = context.watch<ContactsBloc>().state;
    final loansState = context.watch<LoansBloc>().state;

    if (contactsState is ContactsError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Контакт')),
        body: Center(child: Text(contactsState.message)),
      );
    }
    if (contactsState is! ContactsLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (loansState is LoansError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Контакт')),
        body: Center(child: Text(loansState.message)),
      );
    }
    if (loansState is! LoansLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final contact = contactsState.byId(contactId);
    if (contact == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Контакт')),
        body: const Center(child: Text('Контакт не знайдено')),
      );
    }

    final contactLoans =
        loansState.loans.where((l) => l.contactId == contactId).toList()
          ..sort((a, b) => b.issueDate.compareTo(a.issueDate));

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Контакт'),
        actions: [
          IconButton(
            tooltip: 'Редагувати',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                openScreen(context, ContactFormScreen(contact: contact)),
          ),
          IconButton(
            tooltip: 'Видалити',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, contact, contactLoans),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.medium),
            children: [
              Center(child: ContactAvatar(contact: contact, radius: 48)),
              const SizedBox(height: AppSpacing.medium),
              Text(
                contact.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              if (contact.note.isNotEmpty)
                Text(
                  contact.note,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              const SizedBox(height: AppSpacing.medium),
              Center(
                child: FilledButton.tonalIcon(
                  onPressed: () => openScreen(
                    context,
                    LoanFormScreen(initialContactId: contact.id),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Позичити'),
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              if (contact.phone.isNotEmpty || contact.email.isNotEmpty)
                Card(
                  child: Column(
                    children: [
                      if (contact.phone.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: Text(contact.phone),
                          subtitle: const Text('Телефон'),
                        ),
                      if (contact.email.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.mail_outline),
                          title: Text(contact.email),
                          subtitle: const Text('Email'),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.medium),
              Text('Історія позик', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.small),
              if (contactLoans.isEmpty)
                Text('Позик ще немає', style: theme.textTheme.bodyMedium)
              else
                for (final loan in contactLoans)
                  LoanTile(
                    loan: loan,
                    contactName: contact.name,
                    onTap: () =>
                        openScreen(context, LoanDetailsScreen(loanId: loan.id)),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
