part of 'profile_bloc.dart';

enum ProfileStatus { initial, loaded, saving, saved, failure }

class ProfileState {
  final ProfileStatus status;
  final String name;
  final String email;
  final String? photoUrl;
  final String? error;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.name = '',
    this.email = '',
    this.photoUrl,
    this.error,
  });

  ProfileState copyWith({ProfileStatus? status, String? error}) {
    return ProfileState(
      status: status ?? this.status,
      name: name,
      email: email,
      photoUrl: photoUrl,
      error: error,
    );
  }
}