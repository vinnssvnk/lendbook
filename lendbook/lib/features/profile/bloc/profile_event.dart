part of 'profile_bloc.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileStarted extends ProfileEvent {
  const ProfileStarted();
}

final class ProfileSaved extends ProfileEvent {
  final String name;
  final String photoUrl;

  const ProfileSaved({required this.name, required this.photoUrl});
}