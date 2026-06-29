import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AmbientSoundService {
  AmbientSoundService._();
  static final AmbientSoundService instance = AmbientSoundService._();

  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer(); // For page flip sound
  bool _isPlaying = false;
  double _volume = 0.5;

  bool get isPlaying => _isPlaying;
  double get volume => _volume;
  Stream<bool> get playingStream => _player.playingStream;

  // For ambient noise
  final String _defaultUrl = 'https://actions.google.com/sounds/v1/water/rain_on_roof.ogg';
  // For page flip sound (short foley)
  final String _pageFlipUrl = 'https://actions.google.com/sounds/v1/foley/turning_page.ogg';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _volume = prefs.getDouble('ambient_volume') ?? 0.5;
    
    await _player.setLoopMode(LoopMode.one);
    await _player.setVolume(_volume);
    
    // Attempt to set audio source (doesn't play yet)
    try {
      await _player.setAudioSource(AudioSource.uri(Uri.parse(_defaultUrl)));
      await _sfxPlayer.setAudioSource(AudioSource.uri(Uri.parse(_pageFlipUrl)));
    } catch (e) {
      // Ignored for now
    }
  }

  Future<void> playPageFlipSound() async {
    final prefs = await SharedPreferences.getInstance();
    final bool sfxEnabled = prefs.getBool('page_flip_sfx') ?? true;
    if (!sfxEnabled) return;

    try {
      await _sfxPlayer.seek(Duration.zero);
      await _sfxPlayer.play();
    } catch (e) {
      // Ignored
    }
  }

  Future<void> togglePlay() async {
    if (_isPlaying) {
      await stop();
    } else {
      await play();
    }
  }

  Future<void> play() async {
    try {
      _isPlaying = true;
      await _player.play();
    } catch (e) {
      _isPlaying = false;
    }
  }

  Future<void> stop() async {
    _isPlaying = false;
    await _player.pause();
  }

  Future<void> setVolume(double newVolume) async {
    _volume = newVolume;
    await _player.setVolume(_volume);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('ambient_volume', _volume);
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
