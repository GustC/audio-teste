import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:proximity_sensor/proximity_sensor.dart';
import 'package:flutter_audio_output/flutter_audio_output.dart';

enum AudioRoute { speaker, earpiece, bluetooth, headphones, auto }

class AudioRouteManager {
  StreamSubscription<dynamic>? _proximitySub;

  final ValueNotifier<AudioRoute> currentRoute = ValueNotifier(AudioRoute.speaker);

  bool _running = false;
  bool _isNear = false;

  AudioRoute _manualRoute = AudioRoute.auto;

  Future<void> startRouting() async {
    if (_running) return;

    _running = true;

    await _evaluateRouting();
    _listenProximity();
  }

  Future<void> stopRouting() async {
    _running = false;

    await _proximitySub?.cancel();
    _proximitySub = null;

    await FlutterAudioOutput.changeToSpeaker();
  }

  Future<void> setManualRoute(AudioRoute route) async {
    _manualRoute = route;

    if (route == AudioRoute.auto) {
      await _evaluateRouting();
    } else {
      await _applyRoute(route);
    }
  }

  void _listenProximity() async {
    FlutterError.onError = (FlutterErrorDetails details) {
      if (foundation.kDebugMode) {
        FlutterError.dumpErrorToConsole(details);
      }
    };
    if (Platform.isAndroid) {
      // await ProximitySensor.setProximityScreenOff(true).onError((error, stackTrace) {
      //   if (foundation.kDebugMode) {
      //     debugPrint("could not enable screen off functionality");
      //   }
      //   return null;
      // });
    }
    _proximitySub = ProximitySensor.events.listen((event) async {
      print("Proximity event: $event");
      if (!_running) return;

      final near = event > 0;
      print("Proximity event: $event, near: $near");
      if (near == _isNear) return;

      _isNear = near;

      await _evaluateRouting();
    });
  }

  Future<AudioRoute?> _detectExternalDevice() async {
    final device = await FlutterAudioOutput.getCurrentOutput();

    if (device.port.name == "bluetooth") {
      return AudioRoute.bluetooth;
    }

    if (device.port.name == "headphones") {
      return AudioRoute.headphones;
    }

    return null;
  }

  Future<void> _evaluateRouting() async {
    if (!_running) return;
    print('_evaluateRouting _manualRoute: $_manualRoute');
    if (_manualRoute != AudioRoute.auto) {
      await _applyRoute(_manualRoute);
      return;
    }

    final externalD = await _detectExternalDevice();
    print('_evaluateRouting externalD: $externalD');
    if (externalD != null) {
      currentRoute.value = externalD;
      return;
    }

    print('_evaluateRouting _isNear: $_isNear');
    if (_isNear) {
      await _applyRoute(AudioRoute.earpiece);
    } else {
      await _applyRoute(AudioRoute.speaker);
    }
  }

  Future<void> _applyRoute(AudioRoute route) async {
    print('_applyRoute route: $route');
    if (route == currentRoute.value) return;

    switch (route) {
      case AudioRoute.speaker:
        final result = await FlutterAudioOutput.changeToSpeaker();
        print('changeToSpeaker result - AudioRoute.speaker: $result');
        break;

      case AudioRoute.earpiece:
        final result = await FlutterAudioOutput.changeToReceiver();
        print('changeToReceiver result - AudioRoute.earpiece: $result');
        break;

      case AudioRoute.bluetooth:
      case AudioRoute.headphones:
        break;

      case AudioRoute.auto:
        return;
    }

    currentRoute.value = route;
  }

  Future<void> dispose() async {
    await stopRouting();
    currentRoute.dispose();
  }
}
