import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lendbook/app/auth_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/repositories/auth_repository.dart';
import '../core/repositories/contact_repository.dart';
import '../core/repositories/loan_repository.dart';
import '../core/repositories/settings_repository.dart';
import '../core/repositories/storage_repository.dart';
import '../core/services/analytics_service.dart';
import '../features/auth/bloc/auth_bloc.dart';
import '../features/contacts/bloc/contacts_bloc.dart';
import '../features/loans/bloc/loans_bloc.dart';
import '../features/profile/bloc/profile_bloc.dart';
import '../features/settings/cubit/settings_cubit.dart';
import 'app_theme.dart';
import '../core/constants/app_environment.dart';

class LendBookApp extends StatelessWidget {
  final SharedPreferences preferences;

  const LendBookApp({super.key, required this.preferences});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepository()),
        RepositoryProvider<SettingsRepository>(
          create: (_) => SettingsRepository(preferences),
        ),
        RepositoryProvider<LoanRepository>(
          create: (_) => FirestoreLoanRepository(),
        ),
        RepositoryProvider<ContactRepository>(
          create: (_) => FirestoreContactRepository(),
        ),
        RepositoryProvider<StorageRepository>(
          create: (_) => FirebaseStorageRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AuthBloc(context.read<AuthRepository>())
                  ..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (context) =>
                ProfileBloc(context.read<AuthRepository>())
                  ..add(const ProfileStarted()),
          ),
          BlocProvider(
            create: (context) =>
                SettingsCubit(context.read<SettingsRepository>()),
          ),
          
          
          BlocProvider(
            create: (context) => LoansBloc(context.read<LoanRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                ContactsBloc(context.read<ContactRepository>()),
          ),
        ],
        
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (previous, current) =>
              previous.themeMode != current.themeMode,
          builder: (context, settings) {
            return MaterialApp(
              title: AppEnvironment.appTitle,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              locale: const Locale('uk'),
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: const [Locale('uk'), Locale('en')],
              navigatorObservers: [AnalyticsService.observer],
              home: const AuthGate(),
            );
          },
        ),
      ),
    );
  }
}