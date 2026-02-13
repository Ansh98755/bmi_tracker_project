part of 'user_bloc.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();
  @override
  List<Object?> get props => [];
}

class UserLoadProfiles extends UserEvent {
  final String authUserId;
  const UserLoadProfiles({required this.authUserId});
  @override
  List<Object?> get props => [authUserId];
}

class UserAddProfile extends UserEvent {
  final String authUserId;
  final UserProfile profile;
  const UserAddProfile({required this.authUserId, required this.profile});
  @override
  List<Object?> get props => [authUserId, profile];
}

class UserUpdateProfile extends UserEvent {
  final String authUserId;
  final UserProfile profile;
  const UserUpdateProfile({required this.authUserId, required this.profile});
  @override
  List<Object?> get props => [authUserId, profile];
}

class UserDeleteProfile extends UserEvent {
  final String authUserId;
  final String profileId;
  const UserDeleteProfile({required this.authUserId, required this.profileId});
  @override
  List<Object?> get props => [authUserId, profileId];
}

class UserSwitchProfile extends UserEvent {
  final String authUserId;
  final String profileId;
  const UserSwitchProfile({required this.authUserId, required this.profileId});
  @override
  List<Object?> get props => [authUserId, profileId];
}

class UserAddWeightEntry extends UserEvent {
  final String authUserId;
  final DateTime date;
  final double weightKg;
  const UserAddWeightEntry({
    required this.authUserId,
    required this.date,
    required this.weightKg,
  });
  @override
  List<Object?> get props => [authUserId, date, weightKg];
}
