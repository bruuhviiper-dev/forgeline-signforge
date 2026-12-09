import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RateService {
  static const _keyActions = 'rate_positive_actions';
  static const _threshold  = 3;

  Future<void> registerPositiveAction() async {
    final prefs   = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyActions) ?? 0;
    final updated = current + 1;
    await prefs.setInt(_keyActions, updated);
    if (updated >= _threshold) {
      await _requestReview();
      await prefs.setInt(_keyActions, 0);
    }
  }

  Future<void> _requestReview() async {
    final review = InAppReview.instance;
    if (await review.isAvailable()) {
      await review.requestReview();
    }
  }
}
