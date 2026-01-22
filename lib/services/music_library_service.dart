import 'dart:io';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/song.dart';

class MusicLibraryService {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    // iOS and macOS permissions are handled through Info.plist
    return true;
  }

  Future<List<Song>> getSongs() async {
    try {
      if (Platform.isAndroid) {
        return await _getAndroidSongs();
      } else if (Platform.isIOS || Platform.isMacOS) {
        return await _getIOSMacOSSongs();
      }
      return [];
    } catch (e) {
      print('Error getting songs: $e');
      return [];
    }
  }

  Future<List<Song>> _getAndroidSongs() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) {
      return [];
    }

    final songs = await _audioQuery.querySongs(
      sortType: null,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    return songs.map((song) {
      return Song(
        id: song.id.toString(),
        title: song.title,
        artist: song.artist ?? 'Unknown Artist',
        album: song.album ?? 'Unknown Album',
        albumArt: null,
        path: song.data,
        duration: song.duration ?? 0,
        year: null,
      );
    }).toList();
  }

  Future<List<Song>> _getIOSMacOSSongs() async {
    // For iOS/macOS, we'll scan common music directories
    // In a real app, you might want to use file_picker or allow users to select folders
    final List<Song> songs = [];
    
    try {
      if (Platform.isMacOS) {
        // Common macOS music directories
        final homeDir = Platform.environment['HOME'];
        if (homeDir != null) {
          final musicDirs = [
            path.join(homeDir, 'Music'),
            path.join(homeDir, 'Downloads'),
          ];
          
          for (final dir in musicDirs) {
            final directory = Directory(dir);
            if (await directory.exists()) {
              await _scanDirectory(directory, songs);
            }
          }
        }
      } else if (Platform.isIOS) {
        // iOS requires using file_picker or accessing iTunes library
        // For now, return empty list - users can add files manually
        return [];
      }
    } catch (e) {
      print('Error scanning directories: $e');
    }
    
    return songs;
  }

  Future<void> _scanDirectory(Directory dir, List<Song> songs) async {
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is File) {
          final ext = path.extension(entity.path).toLowerCase();
          if (['.mp3', '.m4a', '.aac', '.flac', '.wav', '.ogg'].contains(ext)) {
            final fileName = path.basenameWithoutExtension(entity.path);
            songs.add(Song(
              id: entity.path,
              title: fileName,
              artist: 'Unknown Artist',
              album: 'Unknown Album',
              albumArt: null,
              path: entity.path,
              duration: 0, // Would need to read metadata
              year: null,
            ));
          }
        }
      }
    } catch (e) {
      print('Error scanning directory ${dir.path}: $e');
    }
  }

  Future<List<Song>> searchSongs(String query) async {
    final allSongs = await getSongs();
    final lowerQuery = query.toLowerCase();
    return allSongs.where((song) {
      return song.title.toLowerCase().contains(lowerQuery) ||
          song.artist.toLowerCase().contains(lowerQuery) ||
          song.album.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Future<List<Song>> getSongsByArtist(String artist) async {
    final allSongs = await getSongs();
    return allSongs.where((song) => song.artist == artist).toList();
  }

  Future<List<Song>> getSongsByAlbum(String album) async {
    final allSongs = await getSongs();
    return allSongs.where((song) => song.album == album).toList();
  }

  Future<List<String>> getArtists() async {
    final songs = await getSongs();
    return songs.map((s) => s.artist).toSet().toList()..sort();
  }

  Future<List<String>> getAlbums() async {
    final songs = await getSongs();
    return songs.map((s) => s.album).toSet().toList()..sort();
  }
}
