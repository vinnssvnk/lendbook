import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/contact.dart';
import '../../core/models/loan.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/widgets/contact_tile.dart';
import '../loans/bloc/loans_bloc.dart';
import 'bloc/contacts_bloc.dart';
import 'contact_details_screen.dart';
import 'contact_form_screen.dart';
import 'contact_summary.dart';


class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  List<Object> _withLetters(List<Contact> contacts) {
    final entries = <Object>[];
    String? current;
    for (final c in contacts) {
      final letter = c.name.trim()[0].toUpperCase();
      if (letter != current) {
        entries.add(letter);
        current = letter;
      }
      entries.add(c);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final loansState = context.watch<LoansBloc>().state;
    final loans = loansState is LoansLoaded ? loansState.loans : <Loan>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Контакти')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Новий контакт',
        onPressed: () => openScreen(context, const ContactFormScreen()),
        child: const Icon(Icons.person_add_alt_1),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: BlocBuilder<ContactsBloc, ContactsState>(
            builder: (context, state) {
              if (state is ContactsError) {
                return Center(child: Text(state.message));
              }
              if (state is! ContactsLoaded) {
                return const Center(child: CircularProgressIndicator());
              }

              final contacts = state.visible;
              final entries = _withLetters(contacts);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.medium),
                    child: TextField(
                      onChanged: (value) => context
                          .read<ContactsBloc>()
                          .add(ContactsSearchChanged(value)),
                      decoration: InputDecoration(
                        hintText: "Пошук за ім'ям або телефоном",
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: contacts.isEmpty
                        ? const Center(child: Text('Контактів не знайдено'))
                        : CustomScrollView(
                            slivers: [
                              SliverList.builder(
                                itemCount: entries.length,
                                itemBuilder: (context, index) {
                                  final entry = entries[index];
                                  if (entry is String) {
                                    return _LetterHeader(letter: entry);
                                  }
                                  final contact = entry as Contact;
                                  final summary =
                                      contactSummary(loans, contact.id);
                                  return ContactTile(
                                    contact: contact,
                                    subtitle: summary.text,
                                    warning: summary.hasOverdue,
                                    onTap: () => openScreen(
                                      context,
                                      ContactDetailsScreen(
                                        contactId: contact.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              // відступ, щоб кнопка «+» не закривала останній рядок
                              const SliverToBoxAdapter(
                                child: SizedBox(height: 96),
                              ),
                            ],
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LetterHeader extends StatelessWidget {
  final String letter;

  const _LetterHeader({required this.letter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.large,
        AppSpacing.medium,
        AppSpacing.medium,
        AppSpacing.small,
      ),
      child: Text(
        letter,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}