import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import '../models/song.dart';
import '../services/music_service.dart';
import '../services/music_library_service.dart';
import '../services/metadata_service.dart';

class MusicProvider extends ChangeNotifier {
  final MusicService _musicService = MusicService();
  final MusicLibraryService _libraryService = MusicLibraryService();
  
  List<Song> _songs = [];
  Song? _currentSong;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isLoading = false;
  String _searchQuery = '';

  // Getters
  List<Song> get songs => _songs;
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  MusicProvider() {
    _init();
  }

  void _init() {
    _musicService.songsStream.listen((songs) {
      _songs = songs;
      notifyListeners();
    });

    _musicService.currentSongStream.listen((song) {
      _currentSong = song;
      notifyListeners();
    });

    _musicService.isPlayingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });

    _musicService.positionStream.listen((position) {
      _position = position;
      notifyListeners();
    });

    _musicService.durationStream.listen((duration) {
      _duration = duration;
      notifyListeners();
    });
  }

  Future<void> loadSongs() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final songs = await _libraryService.getSongs();
      await _musicService.setSongs(songs);
    } catch (e) {
      print('Error loading songs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> playSong(Song song) async {
    await _musicService.playSong(song);
  }

  Future<void> play() async {
    await _musicService.play();
  }

  Future<void> pause() async {
    await _musicService.pause();
  }

  Future<void> next() async {
    await _musicService.next();
  }

  Future<void> previous() async {
    await _musicService.previous();
  }

  Future<void> seek(Duration position) async {
    await _musicService.seek(position);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Playback mode methods
  RepeatMode get repeatMode => _musicService.repeatMode;
  bool get shuffleMode => _musicService.shuffleMode;

  Future<void> setRepeatMode(RepeatMode mode) async {
    await _musicService.setRepeatMode(mode);
    notifyListeners();
  }

  Future<void> setShuffleMode(bool enabled) async {
    await _musicService.setShuffleMode(enabled);
    notifyListeners();
  }

  /// Scan directory for music files
  Future<List<Song>> _scanDirectoryForMusic(Directory dir) async {
    final List<Song> songs = [];
    final audioExtensions = ['.mp3', '.m4a', '.aac', '.flac', '.wav', '.ogg'];
    
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is File) {
          final ext = path.extension(entity.path).toLowerCase();
          if (audioExtensions.contains(ext)) {
            try {
              // Read metadata
              final metadata = await MetadataService.readMetadata(entity.path);
              
              // Find lyrics and cover art
              final lyricsPath = MetadataService.findLyricsFile(entity.path);
              final coverArtPath = MetadataService.findCoverArt(entity.path);
              
              // Use embedded album art if available, otherwise use file
              String? albumArt = metadata['albumArt'];
              if (albumArt == null && coverArtPath != null) {
                albumArt = coverArtPath;
              }
              
              final song = Song(
                id: entity.path,
                title: metadata['title'] as String,
                artist: metadata['artist'] as String,
                album: metadata['album'] as String,
                albumArt: albumArt,
                path: entity.path,
                duration: metadata['duration'] as int,
                year: metadata['year'] as int?,
                lyricsPath: lyricsPath,
                coverArtPath: coverArtPath,
              );
              
              songs.add(song);
            } catch (e) {
              print('Error processing file ${entity.path}: $e');
            }
          }
        }
      }
    } catch (e) {
      print('Error scanning directory: $e');
    }
    
    return songs;
  }

  List<Song> get filteredSongs {
    if (_searchQuery.isEmpty) {
      return _songs;
    }
    final query = _searchQuery.toLowerCase();
    return _songs.where((song) {
      return song.title.toLowerCase().contains(query) ||
          song.artist.toLowerCase().contains(query) ||
          song.album.toLowerCase().contains(query);
    }).toList();
  }

  /// Open single or multiple music files
  Future<void> openLocalFile() async {
    try {
      print('Opening file picker...');
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'aac', 'flac', 'wav', 'ogg'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        await _processFiles(result.files.map((f) => f.path!).whereType<String>().toList());
      }
    } catch (e, stackTrace) {
      print('Error opening local file: $e');
      print('Stack trace: $stackTrace');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Open folder and scan for music files
  Future<void> openFolder() async {
    try {
      print('Opening folder picker...');
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory != null) {
        _isLoading = true;
        notifyListeners();

        final dir = Directory(selectedDirectory);
        final newSongs = await _scanDirectoryForMusic(dir);

        if (newSongs.isNotEmpty) {
          // Filter out duplicates
          final existingPaths = _songs.map((s) => s.path).toSet();
          final uniqueSongs = newSongs.where((s) => !existingPaths.contains(s.path)).toList();
          
          if (uniqueSongs.isNotEmpty) {
            final updatedSongs = [..._songs, ...uniqueSongs];
            await _musicService.setSongs(updatedSongs);
            print('Added ${uniqueSongs.length} new songs from folder');
          }
        }

        _isLoading = false;
        notifyListeners();
      }
    } catch (e, stackTrace) {
      print('Error opening folder: $e');
      print('Stack trace: $stackTrace');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Process list of file paths
  Future<void> _processFiles(List<String> filePaths) async {
    _isLoading = true;
    notifyListeners();

    final List<Song> newSongs = [];
    
    for (final filePath in filePaths) {
      try {
        final fileObj = File(filePath);
        if (await fileObj.exists()) {
          // Check if song already exists
          final existingIndex = _songs.indexWhere((s) => s.path == filePath);
          if (existingIndex == -1) {
            // Read metadata
            final metadata = await MetadataService.readMetadata(filePath);
            
            // Find lyrics and cover art
            final lyricsPath = MetadataService.findLyricsFile(filePath);
            final coverArtPath = MetadataService.findCoverArt(filePath);
            
            // Use embedded album art if available, otherwise use file
            String? albumArt = metadata['albumArt'];
            if (albumArt == null && coverArtPath != null) {
              albumArt = coverArtPath;
            }
            
            final song = Song(
              id: filePath,
              title: metadata['title'] as String,
              artist: metadata['artist'] as String,
              album: metadata['album'] as String,
              albumArt: albumArt,
              path: filePath,
              duration: metadata['duration'] as int,
              year: metadata['year'] as int?,
              lyricsPath: lyricsPath,
              coverArtPath: coverArtPath,
            );
            
            newSongs.add(song);
          }
        }
      } catch (e) {
        print('Error processing file $filePath: $e');
      }
    }

    if (newSongs.isNotEmpty) {
      final updatedSongs = [..._songs, ...newSongs];
      await _musicService.setSongs(updatedSongs);
      print('Added ${newSongs.length} new songs to playlist');
    }

    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _musicService.dispose();
    super.dispose();
  }
}
