import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the user has completed or skipped onboarding.
abstract interface class OnboardingStorage {
  Future<bool> hasSeenOnboarding();
  Future<void> markOnboardingSeen();
}

/// [OnboardingStorage] backed by [SharedPreferences].
class SharedPreferencesOnboardingStorage implements OnboardingStorage {
  static const String _hasSeenOnboardingKey = 'vgreen_has_seen_onboarding';

  @override
  Future<bool> hasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_hasSeenOnboardingKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> markOnboardingSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hasSeenOnboardingKey, true);
    } catch (_) {
      // No-op in test environments without platform channel registration.
    }
  }
}

/// Global [OnboardingStorage] provider.
final onboardingStorageProvider = Provider<OnboardingStorage>((ref) {
  return SharedPreferencesOnboardingStorage();
});
