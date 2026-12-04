import 'package:flutter/services.dart';

/// أصوات وإحساس لمسي مبنية على أدوات النظام داخل Flutter نفسها،
/// بدون أي ملفات صوت مرفقة في المشروع.
class Fx {
  Fx._();

  static bool enabled = true;

  static Future<void> tap() async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
  }

  static Future<void> correct() async {
    if (!enabled) return;
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.mediumImpact();
  }

  static Future<void> wrong() async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
  }

  static Future<void> tick() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
  }

  static Future<void> win() async {
    if (!enabled) return;
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.vibrate();
  }

  static Future<void> lifeline() async {
    if (!enabled) return;
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.lightImpact();
  }
}
