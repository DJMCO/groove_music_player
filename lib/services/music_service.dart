import 'dart:async';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';

class MusicService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<Song> _songs = [];
  List<Song> _originalSongs = []; // Original order for shuffle
  int _currentIndex = -1;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  RepeatMode _repeatMode = RepeatMode.off;
  bool _shuffleMode = false;
  
  final StreamController<List<Song>> _songsController = StreamController<List<Song>>.broadcast();
  final StreamController<Song?> _currentSongController = StreamController<Song?>.broadcast();
  final StreamController<bool> _isPlayingController = StreamController<bool>.broadcast();
  final StreamController<Duration> _positionController = StreamController<Duration>.broadcast();
  final StreamController<Duration> _durationController = StreamController<Duration>.broadcast();

  // Getters
  List<Song> get songs => _songs;
  Song? get currentSong => _currentIndex >= 0 && _currentIndex < _songs.length ? _songs[_currentIndex] : null;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  int get currentIndex => _currentIndex;
  RepeatMode get repeatMode => _repeatMode;
  bool get shuffleMode => _shuffleMode;

  // Streams
  Stream<List<Song>> get songsStream => _songsController.stream;
  Stream<Song?> get currentSongStream => _currentSongController.stream;
  Stream<bool> get isPlayingStream => _isPlayingController.stream;
  Stream<Duration> get positionStream => _positionController.stream;
  Stream<Duration> get durationStream => _durationController.stream;

  MusicService() {
    _init();
  }

  void _init() {
    _audioPlayer.positionStream.listen((position) {
      _position = position;
      _positionController.add(position);
    });

    _audioPlayer.durationStream.listen((duration) {
      _duration = duration ?? Duration.zero;
      _durationController.add(_duration);
    });

    _audioPlayer.playerStateStream.listen((state) {
      final wasPlaying = _isPlaying;
      _isPlaying = state.playing;
      if (wasPlaying != _isPlaying) {
        _isPlayingController.add(_isPlaying);
      }
    });

    _audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        if (_repeatMode != RepeatMode.one) {
          next();
        } else {
          // Repeat one mode - restart current song
          playSong(_songs[_currentIndex]);
        }
      }
    });
  }

  Future<void> setSongs(List<Song> songs) async {
    _originalSongs = List.from(songs);
    if (_shuffleMode) {
      _songs = List.from(songs)..shuffle();
    } else {
      _songs = songs;
    }
    _songsController.add(_songs);
  }

  Future<void> playSong(Song song) async {
    try {
      final index = _songs.indexWhere((s) => s.id == song.id);
      if (index == -1) return;

      _currentIndex = index;
      _currentSongController.add(song);
      
      // Convert file path to proper URL format
      String audioUrl = song.path;
      if (!audioUrl.startsWith('http://') && !audioUrl.startsWith('https://') && !audioUrl.startsWith('file://')) {
        audioUrl = 'file://$audioUrl';
      }
      
      await _audioPlayer.setUrl(audioUrl);
      await _audioPlayer.play();
      _isPlaying = true;
      _isPlayingController.add(_isPlaying);
    } catch (e) {
      print('Error playing song: $e');
    }
  }

  Future<void> playAtIndex(int index) async {
    if (index >= 0 && index < _songs.length) {
      await playSong(_songs[index]);
    }
  }

  Future<void> play() async {
    if (currentSong != null) {
      await _audioPlayer.play();
      _isPlaying = true;
      _isPlayingController.add(_isPlaying);
    }
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    _isPlayingController.add(_isPlaying);
  }

  Future<void> next() async {
    if (_songs.isEmpty) return;
    
    if (_repeatMode == RepeatMode.one) {
      // Repeat current song
      await playSong(_songs[_currentIndex]);
      return;
    }
    
    if (_currentIndex < _songs.length - 1) {
      _currentIndex++;
    } else {
      // End of playlist
      if (_repeatMode == RepeatMode.all) {
        _currentIndex = 0; // Loop to beginning
      } else {
        return; // Stop at end
      }
    }
    
    await playSong(_songs[_currentIndex]);
  }

  Future<void> previous() async {
    if (_songs.isEmpty) return;
    
    if (_repeatMode == RepeatMode.one) {
      // Repeat current song
      await playSong(_songs[_currentIndex]);
      return;
    }
    
    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      // Beginning of playlist
      if (_repeatMode == RepeatMode.all) {
        _currentIndex = _songs.length - 1; // Loop to end
      } else {
        return; // Stop at beginning
      }
    }
    
    await playSong(_songs[_currentIndex]);
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> setShuffleMode(bool enabled) async {
    _shuffleMode = enabled;
    
    if (enabled) {
      // Shuffle current playlist
      final currentSong = this.currentSong;
      _songs = List.from(_originalSongs)..shuffle();
      
      // Find current song in shuffled list
      if (currentSong != null) {
        final newIndex = _songs.indexWhere((s) => s.id == currentSong.id);
        if (newIndex != -1) {
          _currentIndex = newIndex;
        }
      }
    } else {
      // Restore original order
      final currentSong = this.currentSong;
      _songs = List.from(_originalSongs);
      
      // Find current song in original list
      if (currentSong != null) {
        final newIndex = _songs.indexWhere((s) => s.id == currentSong.id);
        if (newIndex != -1) {
          _currentIndex = newIndex;
        }
      }
    }
    
    _songsController.add(_songs);
  }

  Future<void> setRepeatMode(RepeatMode mode) async {
    _repeatMode = mode;
    await _audioPlayer.setLoopMode(
      mode == RepeatMode.one ? LoopMode.one : 
      mode == RepeatMode.all ? LoopMode.all : LoopMode.off
    );
  }

  void dispose() {
    _audioPlayer.dispose();
    _songsController.close();
    _currentSongController.close();
    _isPlayingController.close();
    _positionController.close();
    _durationController.close();
  }
}

enum RepeatMode { off, one, all }
