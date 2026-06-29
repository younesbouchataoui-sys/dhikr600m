import 'dart:io';
import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio_background/just_audio_background.dart';
import 'package:audio_session/audio_session.dart';

class PlayingAyah {
  final int surah;
  final int ayah;
  PlayingAyah(this.surah, this.ayah);
}

class AudioService {
  static final AudioService instance = AudioService._internal();
  AudioService._internal() {
    _player = AudioPlayer();
    _loadReciter();
    
    // Listen for completion to play next in sequence
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (_isPlayingSequence) {
          _currentIndex++;
          _playNextInSequence();
        }
      }
    });
    _initSession();
  }

  Future<void> _initSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (e) {
      // ignore
    }
  }

  late final AudioPlayer _player;
  AudioPlayer get player => _player;

  String _currentReciter = 'Alafasy_128kbps';
  String get currentReciter => _currentReciter;

  final Map<String, String> reciters = {
    'Alafasy_128kbps': 'مشاري راشد العفاسي',
    'Abdul_Basit_Murattal_192kbps': 'عبد الباسط (مرتل)',
    'Husary_128kbps': 'محمود خليل الحصري',
    'Minshawy_Murattal_128kbps': 'محمد صديق المنشاوي',
    'Yassin_Al_Jazaery_64kbps': 'ياسين الجزائري (ورش)',
    'Omar_Al_Kazabri_64kbps': 'عمر القزابري (ورش)',
    'Ibrahim_Dosary_128kbps': 'إبراهيم الدوسري (ورش)',
    'Ghamadi_40kbps': 'سعد الغامدي',
  };

  // Sequence Playing State
  List<PlayingAyah> _playlist = [];
  int _currentIndex = 0;
  bool _isPlayingSequence = false;
  bool get isPlayingSequence => _isPlayingSequence;

  // Stream to notify UI of currently playing Ayah
  final StreamController<PlayingAyah?> _currentAyahController = StreamController<PlayingAyah?>.broadcast();
  Stream<PlayingAyah?> get currentAyahStream => _currentAyahController.stream;
  PlayingAyah? _currentAyah;
  PlayingAyah? get currentAyah => _currentAyah;

  Future<void> _loadReciter() async {
    final prefs = await SharedPreferences.getInstance();
    _currentReciter = prefs.getString('reciter_id') ?? 'Alafasy_128kbps';
  }

  Future<void> changeReciter(String reciterId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reciter_id', reciterId);
    _currentReciter = reciterId;
    if (_isPlayingSequence) {
      // Restart sequence with new reciter
      final currentPlaylist = List<PlayingAyah>.from(_playlist);
      final index = _currentIndex;
      await stop();
      _playlist = currentPlaylist;
      _currentIndex = index;
      _isPlayingSequence = true;
      _playNextInSequence();
    }
  }

  Future<File?> _getAudioFile(int surah, int ayah) async {
    final surahPadded = surphPadded(surah);
    final ayahPadded = ayah.toString().padLeft(3, '0');
    final fileName = '$surahPadded$ayahPadded.mp3';

    try {
      final cacheDir = await getTemporaryDirectory();
      final reciterDir = Directory('${cacheDir.path}/audio_cache/$_currentReciter');
      if (!reciterDir.existsSync()) {
        reciterDir.createSync(recursive: true);
      }

      final localFile = File('${reciterDir.path}/$fileName');
      
      if (localFile.existsSync() && localFile.lengthSync() > 5000) {
        return localFile;
      }

      final url = 'https://www.everyayah.com/data/$_currentReciter/$fileName';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 15));
      
      if (response.statusCode == 200 && response.bodyBytes.length > 5000) {
        await localFile.writeAsBytes(response.bodyBytes);
        return localFile;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  String surphPadded(int surah) => surah.toString().padLeft(3, '0');

  double _playbackSpeed = 1.0;
  double get playbackSpeed => _playbackSpeed;

  bool _loopMode = false;
  bool get loopMode => _loopMode;

  Future<void> setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    await _player.setSpeed(speed);
  }

  void toggleLoopMode() {
    _loopMode = !_loopMode;
  }

  void setLoopMode(bool value) {
    _loopMode = value;
  }

  /// Start playing a list of Ayahs sequentially
  void playSequence(List<PlayingAyah> playlist) {
    _playlist = playlist;
    _currentIndex = 0;
    _isPlayingSequence = true;
    _playNextInSequence();
  }

  void _playNextInSequence() async {
    if (!_isPlayingSequence || _currentIndex >= _playlist.length) {
      if (_loopMode && _playlist.isNotEmpty && _isPlayingSequence) {
        // Restart sequence if loop mode is active
        _currentIndex = 0;
      } else {
        _isPlayingSequence = false;
        await stop();
        return;
      }
    }

    final item = _playlist[_currentIndex];
    _currentAyah = item;
    _currentAyahController.add(item);

    final success = await _playAyahInternal(item.surah, item.ayah);
    if (!success) {
      // Skip on error
      _currentIndex++;
      _playNextInSequence();
    }
  }

  Future<void> _fadeVolume(double start, double end, int durationMs) async {
    const int steps = 20;
    final int stepDuration = durationMs ~/ steps;
    final double stepChange = (end - start) / steps;
    
    await _player.setVolume(start);
    for (int i = 1; i <= steps; i++) {
      await Future.delayed(Duration(milliseconds: stepDuration));
      // Ensure volume is between 0.0 and 1.0
      double newVol = start + (stepChange * i);
      if (newVol < 0.0) newVol = 0.0;
      if (newVol > 1.0) newVol = 1.0;
      await _player.setVolume(newVol);
    }
  }

  Future<bool> _playAyahInternal(int surahNumber, int ayahNumber) async {
    try {
      final file = await _getAudioFile(surahNumber, ayahNumber);
      final surahPadded = surphPadded(surahNumber);
      final ayahPadded = ayahNumber.toString().padLeft(3, '0');
      
      final mediaItem = MediaItem(
        id: '${surahNumber}_$ayahNumber',
        album: 'القرآن الكريم',
        title: 'سورة $surahNumber - آية $ayahNumber',
        artist: reciters[_currentReciter] ?? 'قارئ',
      );

      await _player.setVolume(1.0); // Ensure volume is max
      if (file != null && file.existsSync()) {
        await _player.setAudioSource(AudioSource.uri(Uri.file(file.path), tag: mediaItem));
      } else {
        final url = 'https://www.everyayah.com/data/$_currentReciter/$surahPadded$ayahPadded.mp3';
        await _player.setAudioSource(AudioSource.uri(Uri.parse(url), tag: mediaItem));
      }
      
      _player.play(); // Start playing
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> pause() async {
    if (_player.playing) {
      await _fadeVolume(1.0, 0.0, 300); // Fade out over 300ms
      await _player.pause();
    }
  }

  Future<void> resume() async {
    await _player.setVolume(0.0);
    await _player.play();
    _fadeVolume(0.0, 1.0, 400); // Fade in
  }

  Future<void> stop() async {
    if (_player.playing) {
      await _fadeVolume(1.0, 0.0, 400); // Fade out gracefully
    }
    _isPlayingSequence = false;
    _currentAyah = null;
    _currentAyahController.add(null);
    await _player.stop();
    await _player.setVolume(1.0); // Reset volume for next time
  }
}
