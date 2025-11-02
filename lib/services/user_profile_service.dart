import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_profile.dart';

class UserProfileService extends ChangeNotifier {
  static const String _profileKey = 'user_profile';
  UserProfile? _profile;

  UserProfile? get profile => _profile;

  Future<void> initialize() async {
    await loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString(_profileKey);

      if (profileJson != null) {
        _profile = UserProfile.fromJson(json.decode(profileJson));
      } else {
        _profile = UserProfile.empty();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading profile: $e');
      _profile = UserProfile.empty();
      notifyListeners();
    }
  }

  Future<void> updateProfile(UserProfile newProfile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileKey, json.encode(newProfile.toJson()));
      _profile = newProfile;
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving profile: $e');
      rethrow;
    }
  }

  Future<void> clearProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_profileKey);
      _profile = UserProfile.empty();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing profile: $e');
    }
  }
}
