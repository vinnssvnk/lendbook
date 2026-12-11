import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/loan_tile.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/widgets/user_avatar.dart';

/// Головний екран: лічильники, позики, що потребують уваги, найближчі повернення.
class HomeScreen extends StatelessWidget {
  final VoidCallback onProfileTap;
  const HomeScreen({super.key, required this.onProfileTap});


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {}, 
        icon: const Icon(Icons.add),
        label: const Text('Нова позика'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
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
                        value: 6,
                        label: 'Позичено мною',
                        icon: Icons.north_east,
                        background: scheme.primaryContainer,
                        foreground: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: StatCard(
                        value: 2,
                        label: 'Позичено мені',
                        icon: Icons.south_west,
                        background: scheme.secondaryContainer,
                        foreground: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: StatCard(
                        value: 1,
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
                const _AttentionCard(),
                const SizedBox(height: AppSpacing.large),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Найближчі повернення',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    TextButton(onPressed: () {}, child: const Text('Усі')),
                  ],
                ),
                for (final loan in upcomingLoans) LoanTile(loan: loan),
              ],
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

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: textTheme.headlineMedium),
              Text(MockUser.today, style: textTheme.bodyMedium),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none),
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

/// Прострочена позика зі швидкими діями.
class _AttentionCard extends StatelessWidget {
  const _AttentionCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Column(
        children: [
          const LoanTile(loan: overdueLoan),
          Padding(
            padding: const EdgeInsets.only(
              right: AppSpacing.small,
              bottom: AppSpacing.small,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none),
                  label: const Text('Нагадати'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {},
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
