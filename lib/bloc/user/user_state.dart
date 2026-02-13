part of 'user_bloc.dart';

abstract class UserState extends Equatable {
  const UserState();
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoading extends UserState {
  const UserLoading();
}

class UserNoProfiles extends UserState {
  const UserNoProfiles();
}

class UserProfilesLoaded extends UserState {
  final List<UserProfile> profiles;
  final UserProfile currentProfile;
  const UserProfilesLoaded({
    required this.profiles,
    required this.currentProfile,
  });
  @override
  List<Object?> get props => [profiles, currentProfile];
}

class UserError extends UserState {
  final String message;
  const UserError(this.message);
  @override
  List<Object?> get props => [message];
}
