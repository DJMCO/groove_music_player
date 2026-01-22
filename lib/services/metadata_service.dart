import 'dart:io';
import 'package:flutter_media_metadata/flutter_media_metadata.dart';
import 'package:path/path.dart' as path;

class MetadataService {
  /// Read metadata from audio file
  static Future<Map<String, dynamic>> readMetadata(String filePath) async {
    try {
      final metadata = await MetadataRetriever.fromFile(File(filePath));
      
      return {
        'title': metadata.trackName ?? path.basenameWithoutExtension(filePath),
        'artist': metadata.trackArtistNames?.isNotEmpty == true 
            ? metadata.trackArtistNames!.first 
            : 'Unknown Artist',
        'album': metadata.albumName ?? 'Unknown Album',
        'duration': metadata.trackDuration ?? 0,
        'year': null, // trackYear not available in this version
        'albumArt': metadata.albumArt != null 
            ? metadata.albumArt 
            : null,
      };
    } catch (e) {
      print('Error reading metadata: $e');
      final fileName = path.basenameWithoutExtension(filePath);
      return {
        'title': fileName,
        'artist': 'Unknown Artist',
        'album': 'Unknown Album',
        'duration': 0,
        'year': null,
        'albumArt': null,
      };
    }
  }

  /// Find lyrics file (.lrc) for a music file
  static String? findLyricsFile(String musicFilePath) {
    final dir = path.dirname(musicFilePath);
    final baseName = path.basenameWithoutExtension(musicFilePath);
    
    // Check for .lrc file with same name
    final lrcPath = path.join(dir, '$baseName.lrc');
    final lrcFile = File(lrcPath);
    
    if (lrcFile.existsSync()) {
      return lrcPath;
    }
    
    return null;
  }

  /// Find cover art image for a music file
  static String? findCoverArt(String musicFilePath) {
    final dir = path.dirname(musicFilePath);
    final baseName = path.basenameWithoutExtension(musicFilePath);
    
    // Common cover art file names
    final coverNames = [
      'cover.jpg',
      'cover.png',
      'folder.jpg',
      'folder.png',
      'album.jpg',
      'album.png',
      '$baseName.jpg',
      '$baseName.png',
    ];
    
    for (final coverName in coverNames) {
      final coverPath = path.join(dir, coverName);
      final coverFile = File(coverPath);
      if (coverFile.existsSync()) {
        return coverPath;
      }
    }
    
    return null;
  }

  /// Read lyrics from .lrc file
  static Future<String?> readLyrics(String? lyricsPath) async {
    if (lyricsPath == null) return null;
    
    try {
      final file = File(lyricsPath);
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (e) {
      print('Error reading lyrics: $e');
    }
    
    return null;
  }

  /// Parse LRC format lyrics
  static Map<int, String> parseLrc(String lrcContent) {
    final Map<int, String> lyrics = {};
    final lines = lrcContent.split('\n');
    
    for (final line in lines) {
      // Match [mm:ss.xx] format
      final regex = RegExp(r'\[(\d{2}):(\d{2})\.(\d{2})\](.*)');
      final match = regex.firstMatch(line);
      
      if (match != null) {
        final minutes = int.parse(match.group(1)!);
        final seconds = int.parse(match.group(2)!);
        final centiseconds = int.parse(match.group(3)!);
        final text = match.group(4)?.trim() ?? '';
        
        if (text.isNotEmpty) {
          final milliseconds = (minutes * 60 + seconds) * 1000 + centiseconds * 10;
          lyrics[milliseconds] = text;
        }
      }
    }
    
    return lyrics;
  }
}
