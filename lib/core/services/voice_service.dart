import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  VoiceService({SpeechToText? speechToText, FlutterTts? flutterTts})
    : _speech = speechToText ?? SpeechToText(),
      _tts = flutterTts ?? FlutterTts();

  final SpeechToText _speech;
  final FlutterTts _tts;
  bool _ttsReady = false;
  double speechRate = 0.47;

  bool get isListening => _speech.isListening;
  bool get isAvailable => _speech.isAvailable;

  Future<bool> initializeSpeech() async {
    return _speech.initialize(onStatus: (_) {}, onError: (_) {});
  }

  Future<bool> startListening({required ValueChanged<String> onResult}) async {
    if (isListening) return true;
    final available = await initializeSpeech();
    if (!available) return false;

    await _speech.listen(
      onResult: (result) => onResult(result.recognizedWords),
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
      ),
    );
    return true;
  }

  Future<void> stopListening() => _speech.stop();
  Future<void> cancelListening() => _speech.cancel();

  Future<void> initializeTts({required bool enabled}) async {
    if (_ttsReady) return;
    await _tts.setSpeechRate(speechRate);
    await _tts.setPitch(1.15);
    await _tts.setVolume(enabled ? 1.0 : 0.0);
    await _selectFriendlyEnglishVoice();
    _ttsReady = true;
  }

  Future<void> _selectFriendlyEnglishVoice() async {
    final available = await _tts.getVoices;
    if (available is! List) return;

    Map<String, String>? preferredVoice;
    var preferredScore = 0;
    for (final item in available) {
      if (item is! Map) continue;
      final name = item['name']?.toString() ?? '';
      final locale = item['locale']?.toString() ?? '';
      if (!locale.toLowerCase().startsWith('en')) continue;

      final gender = item['gender']?.toString().toLowerCase() ?? '';
      final normalizedName = name.toLowerCase();
      var score = gender == 'female' ? 100 : 0;
      if (normalizedName.contains('female')) score += 100;
      if (RegExp(
        r'\b(samantha|ava|jenny|aria|zira|susan|victoria|karen|moira|tessa|serena|allison|salli|joanna|kendra|kimberly|ivy|emma)\b',
      ).hasMatch(normalizedName)) {
        score += 20;
      }

      if (score > preferredScore) {
        preferredScore = score;
        preferredVoice = {
          'name': name,
          'locale': locale,
        };
      }
    }

    if (preferredVoice != null) {
      await _tts.setVoice(preferredVoice);
    }
  }

  Future<void> setEnabled(bool enabled) async {
    await initializeTts(enabled: enabled);
    await _tts.setVolume(enabled ? 1.0 : 0.0);
  }

  Future<void> setSpeechRate(double rate) async {
    speechRate = rate.clamp(0.15, 0.85);
    await _tts.setSpeechRate(speechRate);
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await initializeTts(enabled: true);
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() => _tts.stop();
}
