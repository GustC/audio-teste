import 'package:audioplayers/audioplayers.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();

  Stream<PlayerState> get playerStateStream => _player.onPlayerStateChanged;
  Stream<Duration?> get durationStream => _player.onDurationChanged;
  Stream<Duration> get positionStream => _player.onPositionChanged;

  Future<void> setSource(String source) async {
    await _player.setSource(AssetSource(source));
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume);
  }

  Future<void> play() async {
    await _player.resume();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  bool get isPlaying => _player.state == PlayerState.playing;

  Future<void> dispose() async {
    await _player.dispose();
  }

  Future<Duration?> getDuration() async {
    return await _player.getDuration();
  }
}
