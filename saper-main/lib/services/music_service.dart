import 'package:audioplayers/audioplayers.dart';

class MusicService {
  static final instance = MusicService._();

  MusicService._() {
    _background.setReleaseMode(ReleaseMode.loop);
  }

  final _background = AudioPlayer(playerId: 'background_music');
  final _openEffect = AudioPlayer(playerId: 'open_cell_effect');
  final _resultEffect = AudioPlayer(playerId: 'result_effect');
  var _enabled = false;

  Future<void> setEnabled(bool enabled) async {
    if (_enabled == enabled) {
      return;
    }
    _enabled = enabled;
    if (enabled) {
      await _background.play(AssetSource('audio/background.wav'), volume: 0.18);
    } else {
      await _background.stop();
    }
  }

  Future<void> playOpenCell() async {
    if (!_enabled) {
      return;
    }
    await _openEffect.stop();
    await _openEffect.play(AssetSource('audio/open.wav'), volume: 0.55);
  }

  Future<void> playWin() async {
    if (!_enabled) {
      return;
    }
    await _resultEffect.stop();
    await _resultEffect.play(AssetSource('audio/win.wav'), volume: 0.65);
  }

  Future<void> playLoss() async {
    if (!_enabled) {
      return;
    }
    await _resultEffect.stop();
    await _resultEffect.play(AssetSource('audio/loss.wav'), volume: 0.75);
  }

  Future<void> dispose() async {
    await _background.dispose();
    await _openEffect.dispose();
    await _resultEffect.dispose();
  }
}
