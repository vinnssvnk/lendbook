import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/loan.dart';
import '../../core/widgets/loan_tile.dart';
import '../contacts/bloc/contacts_bloc.dart';
import 'bloc/loans_bloc.dart';
import '../../core/navigation/app_navigation.dart';
import 'loan_details_screen.dart';
import 'loan_form_screen.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  final _searchController = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _searchController.clear();
      context.read<LoansBloc>().add(const LoansSearchChanged(''));
    }
  }

  void _onDismissed(Loan loan) {
    final bloc = context.read<LoansBloc>();
    bloc.add(LoanDeleted(loan.id));

    ScaffoldMessenger.of(context)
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
    final bloc = context.read<LoansBloc>();
    final contacts = context.watch<ContactsBloc>().state;

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Пошук речі або людини',
                  border: InputBorder.none,
                ),
                onChanged: (value) => bloc.add(LoansSearchChanged(value)),
              )
            : const Text('Позики'),
        actions: [
          IconButton(
            tooltip: _searching ? 'Закрити пошук' : 'Пошук',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
          PopupMenuButton<LoanSort>(
            tooltip: 'Сортування',
            icon: const Icon(Icons.sort),
            onSelected: (sort) => bloc.add(LoansSortChanged(sort)),
            itemBuilder: (_) => [
              for (final sort in LoanSort.values)
                PopupMenuItem(
                  value: sort,
                  child: Text(
                    sort.label[0].toUpperCase() + sort.label.substring(1),
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Нова позика',
        onPressed: () => openScreen(context, const LoanFormScreen()),
        child: const Icon(Icons.add),
      ),
      body: Center(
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

              final loans = state.visible(contacts.nameOf);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.medium,
                      AppSpacing.small,
                      AppSpacing.medium,
                      0,
                    ),
                    child: SegmentedButton<LoanDirection>(
                      expandedInsets: EdgeInsets.zero,
                      showSelectedIcon: true,
                      segments: const [
                        ButtonSegment(
                          value: LoanDirection.lent,
                          label: Text('Я позичив'),
                        ),
                        ButtonSegment(
                          value: LoanDirection.borrowed,
                          label: Text('Мені позичили'),
                        ),
                      ],
                      selected: {state.direction},
                      onSelectionChanged: (set) =>
                          bloc.add(LoansDirectionChanged(set.first)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.medium,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.small,
                      children: [
                        for (final filter in LoanFilter.values)
                          ChoiceChip(
                            label: Text(filter.label),
                            selected: state.filter == filter,
                            onSelected: (_) =>
                                bloc.add(LoansFilterChanged(filter)),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.medium,
                      AppSpacing.small,
                      AppSpacing.medium,
                      AppSpacing.small,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Сортування: ${state.sort.label}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ),
                  Expanded(
                    child: loans.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 96),
                            itemCount: loans.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1, indent: 80),
                            itemBuilder: (context, index) {
                              final loan = loans[index];
                              return Dismissible(
                                key: ValueKey(loan.id),
                                direction: DismissDirection.endToStart,
                                background: const _DeleteBackground(),
                                onDismissed: (_) => _onDismissed(loan),
                                child: LoanTile(
                                  loan: loan,
                                  contactName: contacts.nameOf(loan.contactId),
                                  onTap: () => openScreen(
                                    context,
                                    LoanDetailsScreen(loanId: loan.id),
                                  ),
                                ),
                              );
                            },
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

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.large),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: AppSpacing.small),
          Text('Нічого не знайдено', style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
