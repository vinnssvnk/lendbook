import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/loan.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/widgets/loan_tile.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/user_avatar.dart';
import '../contacts/bloc/contacts_bloc.dart';
import '../loans/bloc/loans_bloc.dart';
import '../loans/loan_form_screen.dart';

/// Головний екран: лічильники, позики, що потребують уваги, найближчі повернення.
class HomeScreen extends StatelessWidget {
  final VoidCallback onProfileTap;
  final VoidCallback onLoansTap;

  const HomeScreen({
    super.key,
    required this.onProfileTap,
    required this.onLoansTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final contacts = context.watch<ContactsBloc>().state;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openScreen(context, const LoanFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Нова позика'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BlocBuilder<LoansBloc, LoansState>(
              builder: (context, state) {
                if (state is LoansError) {
                  return Center(child: Text(state.message));
                }
                if (state is! LoansLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }

                final overdue = state.overdueLoans;
                final upcoming = state.upcomingLoans.take(3).toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.medium,
                    AppSpacing.medium,
                    AppSpacing.medium,
                    96,
                  ),
                  children: [
                    _Header(onProfileTap: onProfileTap),
                    const SizedBox(height: AppSpacing.medium),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            value: state.lentCount,
                            label: 'Позичено мною',
                            icon: Icons.north_east,
                            background: scheme.primaryContainer,
                            foreground: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(
                          child: StatCard(
                            value: state.borrowedCount,
                            label: 'Позичено мені',
                            icon: Icons.south_west,
                            background: scheme.secondaryContainer,
                            foreground: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(
                          child: StatCard(
                            value: overdue.length,
                            label: 'Прострочено',
                            icon: Icons.warning_amber_rounded,
                            background: scheme.errorContainer,
                            foreground: scheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.large),
                    Text('Потребує уваги', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.small),
                    if (overdue.isEmpty)
                      Text(
                        'Прострочених позик немає',
                        style: theme.textTheme.bodyMedium,
                      )
                    else
                      _AttentionCard(
                        loan: overdue.first,
                        contactName: contacts.nameOf(overdue.first.contactId),
                        onReturned: () => context
                            .read<LoansBloc>()
                            .add(LoanReturnToggled(overdue.first.id)),
                      ),
                    const SizedBox(height: AppSpacing.large),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Найближчі повернення',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: onLoansTap,
                          child: const Text('Усі'),
                        ),
                      ],
                    ),
                    for (final loan in upcoming)
                      LoanTile(
                        loan: loan,
                        contactName: contacts.nameOf(loan.contactId),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Вітання, дата, сповіщення та аватар.
class _Header extends StatelessWidget {
  final VoidCallback onProfileTap;

  const _Header({required this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = AuthRepository().currentUser;
    final name = user?.displayName ?? '';
    final firstName = name.trim().split(' ').first;
    final greeting = firstName.isEmpty ? 'Привіт' : 'Привіт, $firstName';
    final today =
        MaterialLocalizations.of(context).formatFullDate(DateTime.now());

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: textTheme.headlineMedium),
              Text(today, style: textTheme.bodyMedium),
            ],
          ),
        ),
        const IconButton(
          onPressed: null,
          tooltip: 'Сповіщення ще не налаштовані',
          icon: Icon(Icons.notifications_none),
        ),
        Tooltip(
          message: 'Профіль',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onProfileTap,
            child: UserAvatar(photoUrl: user?.photoURL, name: name),
          ),
        ),
      ],
    );
  }
}
class _AttentionCard extends StatelessWidget {
  final Loan loan;
  final String contactName;
  final VoidCallback onReturned;

  const _AttentionCard({
    required this.loan,
    required this.contactName,
    required this.onReturned,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Column(
        children: [
          LoanTile(loan: loan, contactName: contactName),
          Padding(
            padding: const EdgeInsets.only(
              right: AppSpacing.small,
              bottom: AppSpacing.small,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.notifications_none),
                  label: const Text('Нагадати'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onReturned,
                  icon: const Icon(Icons.check),
                  label: const Text('Повернено'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}