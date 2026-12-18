import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/loan.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/utils/formatters.dart';
import '../contacts/bloc/contacts_bloc.dart';
import 'bloc/loans_bloc.dart';
import 'loan_form_screen.dart';

class LoanDetailsScreen extends StatelessWidget {
  final String loanId;

  const LoanDetailsScreen({super.key, required this.loanId});

  Future<void> _confirmDelete(BuildContext context, Loan loan) async {
    final scheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.delete_outline, color: scheme.error),
        title: const Text('Видалити позику?'),
        content: Text(
          'Запис «${loan.title}» буде видалено. '
          'Дію можна скасувати одразу після видалення.',
        ),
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

    final bloc = context.read<LoansBloc>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(); // закриваємо екран деталей
    bloc.add(LoanDeleted(loan.id));

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Позику «${loan.title}» видалено'),
          action: SnackBarAction(
            label: 'Скасувати',
            onPressed: () => bloc.add(LoanAdded(loan)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<ContactsBloc>().state;

    return BlocBuilder<LoansBloc, LoansState>(
      builder: (context, state) {
        if (state is LoansError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Деталі позики')),
            body: Center(child: Text(state.message)),
          );
        }
        if (state is! LoansLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final loan = state.loans.where((l) => l.id == loanId).firstOrNull;

        // The loan may have been removed while this route was open.
        if (loan == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Деталі позики')),
            body: const Center(child: Text('Позику не знайдено')),
          );
        }

        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final overdue = loan.isOverdue();
        final days = loan.daysLeft();
        final statusText = loan.isReturned
            ? 'Повернено'
            : overdue
                ? 'Прострочено на ${-days} ${pluralDays(-days)}'
                : loan.badge();
        final personLabel = loan.direction == LoanDirection.lent
            ? 'Кому позичено'
            : 'Від кого позичено';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Деталі позики'),
            actions: [
              IconButton(
                tooltip: 'Редагувати',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    openScreen(context, LoanFormScreen(loan: loan)),
              ),
              IconButton(
                tooltip: 'Видалити',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, loan),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.medium),
                children: [
                  _LoanHeader(loan: loan),
                  const SizedBox(height: AppSpacing.medium),
                  Text(loan.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.small),
                  Wrap(
                    spacing: AppSpacing.small,
                    children: [
                      Chip(
                        label: Text(statusText),
                        side: BorderSide.none,
                        backgroundColor: overdue
                            ? scheme.errorContainer
                            : scheme.surfaceContainerHighest,
                        labelStyle: TextStyle(
                          color: overdue
                              ? scheme.onErrorContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      Chip(
                        label: Text(loan.category.label),
                        side: BorderSide.none,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.small),
                  _InfoRow(
                    icon: Icons.person_outline,
                    label: personLabel,
                    value: contacts.nameOf(loan.contactId),
                  ),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Дата видачі',
                    value: formatDate(loan.issueDate),
                  ),
                  _InfoRow(
                    icon: Icons.schedule,
                    label: 'Повернути до',
                    value: formatDate(loan.dueDate),
                    valueColor: overdue ? scheme.error : null,
                  ),
                  if (loan.isReturned)
                    _InfoRow(
                      icon: Icons.check_circle_outline,
                      label: 'Повернено',
                      value: formatDate(loan.returnedAt!),
                    ),
                  _InfoRow(
                    icon: Icons.notifications_none,
                    label: 'Нагадування',
                    value: loan.reminder.label,
                  ),
                  if (loan.note.isNotEmpty)
                    _InfoRow(
                      icon: Icons.notes,
                      label: 'Нотатка',
                      value: loan.note,
                    ),
                  const SizedBox(height: AppSpacing.large),
                  if (loan.isReturned)
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => context
                            .read<LoansBloc>()
                            .add(LoanReturnToggled(loan.id)),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Продовжити'),
                      ),
                    )
                  else
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<LoansBloc>()
                            .add(LoanReturnToggled(loan.id)),
                        icon: const Icon(Icons.check),
                        label: const Text('Позначити як повернене'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}


class _LoanHeader extends StatelessWidget {
  final Loan loan;

  const _LoanHeader({required this.loan});

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      height: 200,
      alignment: Alignment.center,
      color: loan.category.color,
      child: Icon(loan.category.icon, size: 80, color: Colors.black87),
    );
    final url = loan.photoUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: (url == null || url.isEmpty)
          ? iconBox
          : Image.network(
              url,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    ),
              errorBuilder: (context, error, stackTrace) => iconBox,
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.colorScheme.onSurfaceVariant),
      title: Text(label, style: theme.textTheme.bodySmall),
      subtitle: Text(
        value,
        style: theme.textTheme.bodyLarge?.copyWith(color: valueColor),
      ),
    );
  }
}