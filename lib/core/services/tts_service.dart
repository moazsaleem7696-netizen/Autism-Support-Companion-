import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

/// Safe Text-to-Speech service wrapper that degrades gracefully in headless
/// test environments or unsupported desktop targets.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  FlutterTts? _tts;
  double _rate = 0.48;
  bool _initialized = false;

  bool get _isWidgetTest {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  Future<void> _ensureInit() async {
    if (_initialized || _isWidgetTest) return;
    _initialized = true;
    try {
      _tts = FlutterTts();
      await _tts?.setLanguage('en-US').timeout(const Duration(milliseconds: 300));
      await _tts?.setSpeechRate(_rate).timeout(const Duration(milliseconds: 300));
      await _tts?.setPitch(1.0).timeout(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('TTS init unavailable: $e');
      _tts = null;
    }
  }

  Future<void> setRate(double rate) async {
    _rate = rate.clamp(0.25, 1.0);
    if (_isWidgetTest) return;
    try {
      await _tts?.setSpeechRate(_rate).timeout(const Duration(milliseconds: 300));
    } catch (_) {}
  }

  Future<void> speak(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isWidgetTest) return;
    await _ensureInit();
    try {
      await _tts?.stop().timeout(const Duration(milliseconds: 300));
      await _tts?.setSpeechRate(_rate).timeout(const Duration(milliseconds: 300));
      await _tts?.speak(trimmed).timeout(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('TTS speak fallback ($trimmed): $e');
    }
  }

  Future<void> stop() async {
    if (_isWidgetTest) return;
    try {
      await _tts?.stop().timeout(const Duration(milliseconds: 300));
    } catch (_) {}
  }
}
