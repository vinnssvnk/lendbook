import 'package:firebase_auth/firebase_auth.dart';
import '../services/analytics_service.dart';

class AuthException implements Exception{
  final String message;
  const AuthException(this.message);
  
  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;
  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChange => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();
  
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try{
      final credentials = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), 
        password: password,);
        await credentials.user?.updateDisplayName(name.trim());
        await credentials.user?.reload();
        AnalyticsService.logSignUp();
    } on FirebaseAuthException catch(e){
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> signIn({
  required String email,
  required String password,}) async{
    try{
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      AnalyticsService.logLogin();
    } on FirebaseAuthException catch(e){
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> sendPasswordReset({
    required String email,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      AnalyticsService.logEvent('password_reset_requested');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> updateProfile({
    required String name,
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if(user == null){
       throw const AuthException('Потрібно увійти в акаунт');
    }
    try{
      await user.updateDisplayName(name.trim());
      if (photoUrl != null) {
        final trimmedPhotoUrl = photoUrl.trim();
        await user.updatePhotoURL(
          trimmedPhotoUrl.isEmpty ? null : trimmedPhotoUrl,
        );
      }
      await user.reload();
      AnalyticsService.logEvent(
        'profile_updated',
        parameters: {
          'has_photo':
              (photoUrl != null && photoUrl.trim().isNotEmpty) ? 'yes' : 'no',
        },
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;

     if (user == null || email == null) {
      throw const AuthException('Потрібно увійти в акаунт');
    }
    try{
      final credential = EmailAuthProvider.credential(email: email, password: currentPassword);
      await user.reauthenticateWithCredential(credential);
      AnalyticsService.logEvent('password_changed');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException('Поточний пароль введено неправильно');
      }
      throw AuthException(_messageFor(e.code));
    }

    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

   String _messageFor(String code) {
    return switch (code) {
      'invalid-email' => 'Некоректний формат email',
      'invalid-credential' || 'wrong-password' =>
        'Не вдалося увійти. Перевірте email і пароль',
      'too-many-requests' => 'Забагато спроб. Спробуйте пізніше',
      'user-not-found' => 'Акаунт із таким email не знайдено',
      'user-disabled' => 'Цей акаунт заблоковано',
      'network-request-failed' => 'Немає з’єднання з мережею',
      'requires-recent-login' => 'Для цієї дії потрібно увійти повторно',
      'email-already-in-use' => 'Акаунт із таким email уже існує',
      'weak-password' => 'Пароль надто слабкий (мінімум 6 символів)',
      _ => 'Сталася помилка. Спробуйте ще раз',
    };
  }
}

