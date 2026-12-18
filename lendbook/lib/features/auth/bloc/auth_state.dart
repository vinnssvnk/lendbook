part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthFeedback {
  final String message;
  final bool isError;

  const AuthFeedback(this.message, {this.isError = true});
}

class AuthState {
  final AuthStatus status;
  final bool busy;
  final AuthFeedback? feedback;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.busy = false,
    this.feedback,
  });

  AuthState copyWith({
    AuthStatus? status,
    bool? busy,
    AuthFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      busy: busy ?? this.busy,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }
}