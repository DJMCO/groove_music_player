import 'dart:io';
import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/metadata_service.dart';

class LyricsView extends StatefulWidget {
  final Song song;
  final Duration currentPosition;

  const LyricsView({
    super.key,
    required this.song,
    required this.currentPosition,
  });

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  Map<int, String>? _lyrics;
  String? _currentLyric;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLyrics();
  }

  @override
  void didUpdateWidget(LyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song.id != widget.song.id) {
      _loadLyrics();
    } else {
      _updateCurrentLyric();
    }
  }

  Future<void> _loadLyrics() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final lyricsPath = widget.song.lyricsPath;
      if (lyricsPath != null) {
        final lyricsContent = await MetadataService.readLyrics(lyricsPath);
        if (lyricsContent != null) {
          setState(() {
            _lyrics = MetadataService.parseLrc(lyricsContent);
            _isLoading = false;
          });
          _updateCurrentLyric();
          return;
        }
      }
    } catch (e) {
      print('Error loading lyrics: $e');
    }

    setState(() {
      _lyrics = null;
      _isLoading = false;
    });
  }

  void _updateCurrentLyric() {
    if (_lyrics == null || _lyrics!.isEmpty) {
      setState(() {
        _currentLyric = null;
      });
      return;
    }

    final currentMs = widget.currentPosition.inMilliseconds;
    
    // Find the lyric line that should be displayed
    String? lyric;
    int? lyricTime;
    
    for (final entry in _lyrics!.entries) {
      if (entry.key <= currentMs) {
        if (lyricTime == null || entry.key > lyricTime!) {
          lyric = entry.value;
          lyricTime = entry.key;
        }
      }
    }

    setState(() {
      _currentLyric = lyric;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_lyrics == null || _lyrics!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_note,
              size: 48,
              color: Colors.grey.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No lyrics available',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Place a .lrc file with the same name\nas the music file in the same folder',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    // Show all lyrics with current line highlighted
    final currentMs = widget.currentPosition.inMilliseconds;
    final sortedLyrics = _lyrics!.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedLyrics.length,
      itemBuilder: (context, index) {
        final entry = sortedLyrics[index];
        final isCurrent = entry.key <= currentMs &&
            (index == sortedLyrics.length - 1 ||
                sortedLyrics[index + 1].key > currentMs);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            entry.value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: isCurrent
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              fontSize: isCurrent ? 18 : 16,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}
