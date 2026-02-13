import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

/// Local storage for user profiles and weight history using SharedPreferences.
/// Supports multi-user profiles.
class UserStorageService {
  static const _profilesKey = 'bmi_user_profiles';
  static const _currentProfileIdKey = 'bmi_current_profile_id';
  static const _authUserIdKey = 'bmi_auth_user_id';

  SharedPreferences? _prefs;
  Future<SharedPreferences> get _preferences async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Get all profiles for the given auth user
  Future<List<UserProfile>> getProfiles(String authUserId) async {
    final prefs = await _preferences;
    final jsonStr = prefs.getString('${_profilesKey}_$authUserId');
    if (jsonStr == null) return [];
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => UserProfile.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error loading profiles: $e');
      return [];
    }
  }

  /// Save all profiles for the auth user
  Future<void> saveProfiles(String authUserId, List<UserProfile> profiles) async {
    final prefs = await _preferences;
    final list = profiles.map((e) => e.toJson()).toList();
    await prefs.setString('${_profilesKey}_$authUserId', jsonEncode(list));
  }

  /// Add or update a profile
  Future<void> saveProfile(String authUserId, UserProfile profile) async {
    final profiles = await getProfiles(authUserId);
    final idx = profiles.indexWhere((p) => p.id == profile.id);
    if (idx >= 0) {
      profiles[idx] = profile;
    } else {
      profiles.add(profile);
    }
    await saveProfiles(authUserId, profiles);
  }

  /// Delete a profile
  Future<void> deleteProfile(String authUserId, String profileId) async {
    final profiles = await getProfiles(authUserId);
    profiles.removeWhere((p) => p.id == profileId);
    await saveProfiles(authUserId, profiles);
  }

  /// Get current profile ID for the auth user
  Future<String?> getCurrentProfileId(String authUserId) async {
    final prefs = await _preferences;
    return prefs.getString('${_currentProfileIdKey}_$authUserId');
  }

  /// Set current profile
  Future<void> setCurrentProfile(String authUserId, String profileId) async {
    final prefs = await _preferences;
    await prefs.setString('${_currentProfileIdKey}_$authUserId', profileId);
  }

  /// Remember auth state for persistence (Bonus requirement)
  Future<void> setAuthUserId(String? uid) async {
    final prefs = await _preferences;
    if (uid != null) {
      await prefs.setString(_authUserIdKey, uid);
    } else {
      await prefs.remove(_authUserIdKey);
    }
  }

  Future<String?> getLastAuthUserId() async {
    final prefs = await _preferences;
    return prefs.getString(_authUserIdKey);
  }
}
