import 'package:shared_preferences/shared_preferences.dart';

enum EntitlementSource { googlePlay, restored, grace }

class Entitlement {
  final bool isPro;
  final EntitlementSource? source;
  final bool inGrace;

  static const _graceDays = 7;
  static const _keyPro    = 'entitlement_isPro';
  static const _keySrc    = 'entitlement_source';
  static const _keyTs     = 'entitlement_verifiedAt';

  const Entitlement({this.isPro = false, this.source, this.inGrace = false});

  static Future<Entitlement> fromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final isPro = prefs.getBool(_keyPro) ?? false;
    if (!isPro) return const Entitlement();
    final src = prefs.getString(_keySrc);
    final ts  = prefs.getInt(_keyTs) ?? 0;
    final age = DateTime.now().millisecondsSinceEpoch - ts;
    final inGrace =
        age > 0 && age < const Duration(days: _graceDays).inMilliseconds;
    return Entitlement(
      isPro:    true,
      source:   src != null ? EntitlementSource.values.byName(src) : null,
      inGrace:  inGrace,
    );
  }

  Future<void> persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPro, isPro);
    if (source != null) await prefs.setString(_keySrc, source!.name);
    await prefs.setInt(_keyTs, DateTime.now().millisecondsSinceEpoch);
  }
}
