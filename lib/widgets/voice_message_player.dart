import 'package:flutter/material.dart';
import '../services/audio_player_service.dart';
import '../services/audio_route_manager.dart';

class VoiceMessagePlayer extends StatefulWidget {
  final String source;

  const VoiceMessagePlayer({super.key, required this.source});

  @override
  State<VoiceMessagePlayer> createState() => _VoiceMessagePlayerState();
}

class _VoiceMessagePlayerState extends State<VoiceMessagePlayer> {
  final AudioPlayerService _player = AudioPlayerService();
  final AudioRouteManager _routeManager = AudioRouteManager();
  Duration? audioDuration;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    await _player.setSource(widget.source);
    await _player.setVolume(1);
    audioDuration = await _player.getDuration();
  }

  Future<void> _togglePlay() async {
    if (_player.isPlaying) {
      await _player.pause();
      await _routeManager.stopRouting();
    } else {
      await _routeManager.startRouting();
      await _player.play();
    }

    setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    _routeManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: Icon(_player.isPlaying ? Icons.pause : Icons.play_arrow), onPressed: _togglePlay),
            Expanded(
              child: StreamBuilder<Duration>(
                stream: _player.positionStream,
                builder: (_, snapshot) {
                  final position = snapshot.data ?? Duration.zero;

                  return Text("${position.inSeconds}s");
                },
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _routeManager.currentRoute,
              builder: (_, route, __) {
                return Icon(route == AudioRoute.speaker ? Icons.volume_up : Icons.hearing);
              },
            ),
          ],
        ),
        const SizedBox(height: 20),
        StreamBuilder(
          initialData: Duration.zero,
          stream: _player.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            return LinearProgressIndicator(value: audioDuration != null ? position.inMilliseconds / audioDuration!.inMilliseconds : 0);
          },
        ),
      ],
    );
  }
}
