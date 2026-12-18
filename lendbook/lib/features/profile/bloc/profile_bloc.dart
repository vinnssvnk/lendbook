import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/repositories/auth_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _repository;

  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileSaved>(_onSaved);
  }

  ProfileState _fromUser(User? user, ProfileStatus status) {
    return ProfileState(
      status: status,
      name: user?.displayName ?? '',
      email: user?.email ?? '',
      photoUrl: user?.photoURL,
    );
  }


  Future<void> _onStarted(ProfileStarted event, Emitter<ProfileState> emit) {
    return emit.forEach<User?>(
      _repository.userChanges,
      onData: (user) => _fromUser(
        user,
        state.status == ProfileStatus.saving
            ? ProfileStatus.saving
            : ProfileStatus.loaded,
      ),
    );
  }

  Future<void> _onSaved(ProfileSaved e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await _repository.updateProfile(name: e.name, photoUrl: e.photoUrl);
      emit(_fromUser(_repository.currentUser, ProfileStatus.saved));
    } on AuthException catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, error: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          error: 'Не вдалося зберегти профіль',
        ),
      );
    }
  }
}