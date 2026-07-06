import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// TextScaler que só aumenta fontes pequenas (≤ [maxFontSizeToScale]).
/// Fontes maiores (títulos, headers) não são afetadas pelo zoom de acessibilidade.
class SmallTextScaler extends TextScaler {
  const SmallTextScaler(this._factor);

  final double _factor;

  /// Fontes acima deste limite NÃO serão escaladas.
  static const double maxFontSizeToScale = 15.0;

  @override
  double scale(double fontSize) {
    if (fontSize <= maxFontSizeToScale) {
      return fontSize * _factor;
    }
    return fontSize;
  }

  @override
  double get textScaleFactor => _factor;

  @override
  bool operator ==(Object other) =>
      other is SmallTextScaler && other._factor == _factor;

  @override
  int get hashCode => _factor.hashCode;
}

class TextScaleProvider extends ChangeNotifier {
  static const String _prefKey = 'virar_text_scale_factor';
  static const double minScale = 1.0;
  static const double maxScale = 1.5;

  double _scale = 1.0;

  TextScaleProvider() {
    _loadFromPrefs();
  }

  double get scale => _scale;
  bool get isDefault => _scale == minScale;

  void _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(_prefKey) ?? minScale;
      _scale = saved.clamp(minScale, maxScale);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setScale(double value) async {
    final clamped = value.clamp(minScale, maxScale);
    if ((clamped - _scale).abs() < 0.001) return;
    _scale = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefKey, _scale);
    } catch (_) {}
  }

  void increase() => setScale(_scale + 0.1);
  void increaseTo(double target) => setScale(target);
}
