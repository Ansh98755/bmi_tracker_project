import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/user_profile.dart';
import '../../services/user_storage_service.dart';
part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserStorageService _storage;

  UserBloc({required UserStorageService storage})
      : _storage = storage,
        super(const UserInitial()) {
    on<UserLoadProfiles>(_onLoadProfiles);
    on<UserAddProfile>(_onAddProfile);
    on<UserUpdateProfile>(_onUpdateProfile);
    on<UserDeleteProfile>(_onDeleteProfile);
    on<UserSwitchProfile>(_onSwitchProfile);
    on<UserAddWeightEntry>(_onAddWeightEntry);
  }

  Future<void> _onLoadProfiles(
    UserLoadProfiles event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserLoading());
    try {
      final profiles = await _storage.getProfiles(event.authUserId);
      final currentId = await _storage.getCurrentProfileId(event.authUserId);

      if (profiles.isEmpty) {
        emit(const UserNoProfiles());
        return;
      }

      UserProfile current = profiles.first;
      if (currentId != null) {
        final found = profiles.where((p) => p.id == currentId).firstOrNull;
        if (found != null) current = found;
      }

      emit(UserProfilesLoaded(
        profiles: profiles,
        currentProfile: current,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onAddProfile(
    UserAddProfile event,
    Emitter<UserState> emit,
  ) async {
    try {
      final profile = event.profile;
      await _storage.saveProfile(event.authUserId, profile);
      await _storage.setCurrentProfile(event.authUserId, profile.id);

      final existingProfiles = state is UserProfilesLoaded
          ? (state as UserProfilesLoaded).profiles
          : <UserProfile>[];
      final updated = [...existingProfiles, profile];

      emit(UserProfilesLoaded(
        profiles: updated,
        currentProfile: profile,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UserUpdateProfile event,
    Emitter<UserState> emit,
  ) async {
    if (state is! UserProfilesLoaded) return;
    final s = state as UserProfilesLoaded;

    try {
      await _storage.saveProfile(event.authUserId, event.profile);

      final updated = s.profiles
          .map((p) => p.id == event.profile.id ? event.profile : p)
          .toList();
      final current = s.currentProfile.id == event.profile.id
          ? event.profile
          : s.currentProfile;

      emit(UserProfilesLoaded(
        profiles: updated,
        currentProfile: current,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onDeleteProfile(
    UserDeleteProfile event,
    Emitter<UserState> emit,
  ) async {
    if (state is! UserProfilesLoaded) return;
    final s = state as UserProfilesLoaded;

    try {
      await _storage.deleteProfile(event.authUserId, event.profileId);

      final updated = s.profiles.where((p) => p.id != event.profileId).toList();
      if (updated.isEmpty) {
        emit(const UserNoProfiles());
        return;
      }

      UserProfile newCurrent = updated.first;
      if (s.currentProfile.id == event.profileId) {
        await _storage.setCurrentProfile(event.authUserId, newCurrent.id);
      } else {
        newCurrent = s.currentProfile;
      }

      emit(UserProfilesLoaded(
        profiles: updated,
        currentProfile: newCurrent,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onSwitchProfile(
    UserSwitchProfile event,
    Emitter<UserState> emit,
  ) async {
    if (state is! UserProfilesLoaded) return;
    final s = state as UserProfilesLoaded;

    final profile = s.profiles.where((p) => p.id == event.profileId).firstOrNull;
    if (profile == null) return;

    try {
      await _storage.setCurrentProfile(event.authUserId, event.profileId);
      emit(UserProfilesLoaded(
        profiles: s.profiles,
        currentProfile: profile,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onAddWeightEntry(
    UserAddWeightEntry event,
    Emitter<UserState> emit,
  ) async {
    if (state is! UserProfilesLoaded) return;
    final s = state as UserProfilesLoaded;

    final history = List<WeightEntry>.from(s.currentProfile.weightHistory);
    history.add(WeightEntry(date: event.date, weightKg: event.weightKg));
    history.sort((a, b) => a.date.compareTo(b.date));

    final updated = s.currentProfile.copyWith(
      weightKg: event.weightKg,
      weightHistory: history,
    );

    add(UserUpdateProfile(authUserId: event.authUserId, profile: updated));
  }
}
