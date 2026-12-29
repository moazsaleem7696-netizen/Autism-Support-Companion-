import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../data/default_seed_data.dart';
import '../models/app_models.dart';

/// Multi-layer ambient soundscape mixer using bundled offline audio assets.
class SoundService extends ChangeNotifier {
  final Map<String, AudioPlayer> _players = {};
  final Set<String> _activeTrackIds = {};
  double _masterVolume = 0.45;
  int? _sleepTimerMinutes;
  Timer? _sleepTimer;

  Set<String> get activeTrackIds => Set.unmodifiable(_activeTrackIds);
  double get masterVolume => _masterVolume;
  int? get sleepTimerMinutes => _sleepTimerMinutes;

  bool isPlaying(String trackId) => _activeTrackIds.contains(trackId);

  Future<void> toggleTrack(AmbientTrack track) async {
    if (_activeTrackIds.contains(track.id)) {
      _activeTrackIds.remove(track.id);
      try {
        await _players[track.id]?.stop();
      } catch (_) {}
    } else {
      _activeTrackIds.add(track.id);
      try {
        final player = _players.putIfAbsent(track.id, () => AudioPlayer());
        await player.setReleaseMode(ReleaseMode.loop);
        await player.setVolume(_masterVolume);
        await player.play(AssetSource(track.assetPath));
      } catch (e) {
        debugPrint('Audio playback unavailable in this environment: $e');
      }
    }
    notifyListeners();
  }

  Future<void> setVolume(double volume) async {
    _masterVolume = volume.clamp(0.0, 1.0);
    for (final player in _players.values) {
      try {
        await player.setVolume(_masterVolume);
      } catch (_) {}
    }
    notifyListeners();
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = minutes;
    if (minutes != null) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        muteAll();
      });
    }
    notifyListeners();
  }

  Future<void> muteAll() async {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = null;
    _activeTrackIds.clear();
    for (final player in _players.values) {
      try {
        await player.stop();
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> startDefaultRain() async {
    final rain = DefaultSeedData.defaultAmbientTracks.first;
    if (!isPlaying(rain.id)) {
      await toggleTrack(rain);
    }
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    for (final player in _players.values) {
      player.dispose();
    }
    super.dispose();
  }
}
