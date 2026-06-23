import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const String _onboardingDoneKey = 'onboarding_done';

  /// Vérifie si l'onboarding a déjà été complété
  static Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingDoneKey) ?? false;
  }

  /// Marque l'onboarding comme complété
  static Future<void> setOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingDoneKey, true);
  }
}
