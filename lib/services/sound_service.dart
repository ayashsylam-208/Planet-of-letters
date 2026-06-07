import 'package:audioplayers/audioplayers.dart';

class SoundService {
  SoundService._();

  static final AudioPlayer _player = AudioPlayer();
  static final AudioPlayer _overlayFxPlayer = AudioPlayer();
  static final AudioPlayer _overlayVoicePlayer = AudioPlayer();
  static final AudioPlayer _bgmPlayer = AudioPlayer()
    ..setReleaseMode(ReleaseMode.loop);
  static bool _bgmEnabled = true;
  static bool _bgmPlaying = false;

  static bool get isMusicOn => _bgmEnabled && _bgmPlaying;
  //لاستيراد ملفات الاصوات من المجلد
  static Future<void> playAsset(String assetPath) async {
    await _player.play(AssetSource(assetPath));
  }

  static Future<void> playOverlayEffect(String assetPath) async {
    await _overlayFxPlayer.play(AssetSource(assetPath));
  }

  static Future<void> playOverlayVoiceAndWait(String assetPath) async {
    final completed = _overlayVoicePlayer.onPlayerComplete.first;
    await _overlayVoicePlayer.play(AssetSource(assetPath));
    await completed;
  }

  //صوت الضغط على الزر
  static Future<void> click() async {
    await playAsset('sounds/click.mp3');
  }

  //اصوات الحروف
  static Future<void> playLetter(String letter) async {
    final file = '${letter.toLowerCase()}.mp3';
    await playAsset('sounds/words/$file');
  }

  //اصوات الكلمات
  static Future<void> playWord(String fileName) async {
    await playAsset('sounds/words/$fileName');
  }

  static Future<void> playColorSound(String fileName) async {
    await playAsset('sounds/colors/$fileName');
  }

  static Future<void> playNumberSound(int number) async {
    await playAsset('sounds/numbers/$number.mp3');
  }

  static Future<void> playUiTap() async {
    await playAsset('sounds/numbers/mixkit-light-button-2580.wav');
  }

  static Future<void> playFeedback({required bool success}) async {
    final file = success
        ? 'mixkit-correct-answer-reward-952.wav'
        : 'mixkit-wrong-electricity-buzz-955.wav';
    await playAsset('sounds/numbers/$file');
  }

  static Future<void> startBackgroundMusic() async {
    if (!_bgmEnabled) return;
    _bgmPlaying = true;
    await _bgmPlayer.setVolume(0.05);
    await _bgmPlayer.play(AssetSource('music/backgraund_music.mp3'));
  }

  static Future<void> stopBackgroundMusic() async {
    await _bgmPlayer.stop();
    _bgmPlaying = false;
  }

  static Future<void> toggleBackgroundMusic() async {
    _bgmEnabled = !_bgmEnabled;
    if (_bgmEnabled) {
      await startBackgroundMusic();
    } else {
      await stopBackgroundMusic();
    }
  }
}
