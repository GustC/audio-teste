import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import 'package:audio_session/audio_session.dart';

import 'widgets/voice_message_player.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Audio test', theme: ThemeData(primarySwatch: Colors.blue), home: const Home());
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final player = AudioPlayer();
  bool loading = true;
  Duration? audioDuration;
  // Future<void> enableCommunicationMode() async {
  //   final session = await AudioSession.instance;

  //   await session.configure(
  //     const AudioSessionConfiguration(
  //       avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
  //       avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.allowBluetooth,
  //       avAudioSessionMode: AVAudioSessionMode.voiceChat,

  //       androidAudioAttributes: AndroidAudioAttributes(usage: AndroidAudioUsage.voiceCommunication, contentType: AndroidAudioContentType.speech),

  //       androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
  //       androidWillPauseWhenDucked: false,
  //     ),
  //   );

  //   await session.setActive(true);
  // }
  // Future<void> _initAudioSession() async {
  //   final session = await AudioSession.instance;
  //   await session.configure(const AudioSessionConfiguration.music());
  // }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Audio test')), body: Center(child: VoiceMessagePlayer(source: 'audio_test.wav')));
  }
}
