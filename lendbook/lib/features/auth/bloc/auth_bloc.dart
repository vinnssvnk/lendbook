import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<LoginSubmitted>(_onLogin);
    on<RegisterSubmitted>(_onRegister);
    on<PasswordResetRequested>(_onPasswordReset);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    return emit.forEach<User?>(
      _repository.authStateChange,
      onData: (user) => state.copyWith(
        status: user == null
            ? AuthStatus.unauthenticated
            : AuthStatus.authenticated,
      ),
      onError: (_, _) => state.copyWith(
        status: AuthStatus.unauthenticated,
        feedback: const AuthFeedback('Не вдалося перевірити стан входу'),
      ),
    );
  }

  Future<void> _onLogin(LoginSubmitted e, Emitter<AuthState> emit) {
    return _run(
      emit,
      () => _repository.signIn(email: e.email, password: e.password),
    );
  }

  Future<void> _onRegister(RegisterSubmitted e, Emitter<AuthState> emit) {
    return _run(
      emit,
      () => _repository.signUp(
        name: e.name,
        email: e.email,
        password: e.password,
      ),
    );
  }

  Future<void> _onPasswordReset(
    PasswordResetRequested e,
    Emitter<AuthState> emit,
  ) {
    return _run(
      emit,
      () => _repository.sendPasswordReset(email: e.email),
      successMessage:
          'Якщо акаунт із таким email існує, ми надіслали лист '
          'із посиланням. Перевірте пошту',
    );
  }

  Future<void> _onLogout(LogoutRequested e, Emitter<AuthState> emit) =>
      _run(emit, _repository.signOut);

  Future<void> _run(
    Emitter<AuthState> emit,
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    emit(state.copyWith(busy: true, clearFeedback: true));
    try {
      await action();
      emit(
        state.copyWith(
          busy: false,
          feedback: successMessage == null
              ? null
              : AuthFeedback(successMessage, isError: false),
        ),
      );
    } on AuthException catch (e) {
      emit(state.copyWith(busy: false, feedback: AuthFeedback(e.message)));
    } catch (_) {
      emit(
        state.copyWith(
          busy: false,
          feedback: const AuthFeedback('Сталася помилка. Спробуйте ще раз'),
        ),
      );
    }
  }
}
