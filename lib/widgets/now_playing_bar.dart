import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../models/song.dart';
import '../services/music_service.dart' show RepeatMode;

class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, child) {
        if (provider.currentSong == null) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 80,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Progress bar
              _ProgressBar(),
              // Now playing content
              Expanded(
                child: Row(
                  children: [
                    // Album art
                    _AlbumArt(song: provider.currentSong!),
                    // Song info
                    Expanded(
                      child: _SongInfo(song: provider.currentSong!),
                    ),
                    // Controls
                    _PlaybackControls(),
                    // Playback mode controls
                    _PlaybackModeControls(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, child) {
        final position = provider.position;
        final duration = provider.duration;
        final progress = duration.inMilliseconds > 0
            ? position.inMilliseconds / duration.inMilliseconds
            : 0.0;

        return GestureDetector(
          onTapDown: (details) {
            final RenderBox box = context.findRenderObject() as RenderBox;
            final localOffset = box.globalToLocal(details.globalPosition);
            final newPosition = Duration(
              milliseconds: (localOffset.dx / box.size.width * duration.inMilliseconds).round(),
            );
            provider.seek(newPosition);
          },
          child: Container(
            height: 4,
            color: Colors.transparent,
            child: Stack(
              children: [
                Container(
                  color: Colors.grey.withOpacity(0.3),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AlbumArt extends StatelessWidget {
  final Song song;

  const _AlbumArt({required this.song});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: _buildAlbumArt(),
    );
  }

  Widget _buildAlbumArt() {
    if (song.albumArt == null && song.coverArtPath == null) {
      return _PlaceholderIcon();
    }

    String? imagePath = song.coverArtPath ?? song.albumArt;
    
    // Check if it's a local file path
    if (imagePath != null && !imagePath.startsWith('http://') && !imagePath.startsWith('https://')) {
      final file = File(imagePath);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.file(
            file,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _PlaceholderIcon(),
          ),
        );
      }
    }

    // Try as network image or embedded base64
    if (imagePath != null) {
      if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.network(
            imagePath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _PlaceholderIcon(),
          ),
        );
      } else if (imagePath.startsWith('data:image')) {
        // Base64 embedded image
        try {
          final uri = Uri.parse(imagePath);
          if (uri.data != null) {
            // Extract base64 string from data URI
            final base64String = uri.data!.contentAsString();
            final bytes = base64Decode(base64String);
            return ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _PlaceholderIcon(),
              ),
            );
          }
        } catch (e) {
          print('Error decoding base64 image: $e');
        }
      }
    }

    return _PlaceholderIcon();
  }
}

class _PlaceholderIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.music_note,
      color: Colors.grey.withOpacity(0.5),
      size: 30,
    );
  }
}

class _SongInfo extends StatelessWidget {
  final Song song;

  const _SongInfo({required this.song});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            song.title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            song.artist,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PlaybackControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.skip_previous),
              onPressed: provider.songs.isEmpty ? null : () => provider.previous(),
              iconSize: 28,
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary,
              ),
              child: IconButton(
                icon: Icon(provider.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () {
                  if (provider.isPlaying) {
                    provider.pause();
                  } else {
                    provider.play();
                  }
                },
                iconSize: 32,
                color: Colors.white,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.skip_next),
              onPressed: provider.songs.isEmpty ? null : () => provider.next(),
              iconSize: 28,
            ),
            const SizedBox(width: 8),
          ],
        );
      },
    );
  }
}

class _PlaybackModeControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Shuffle button
            IconButton(
              icon: Icon(
                Icons.shuffle,
                color: provider.shuffleMode 
                    ? Theme.of(context).colorScheme.primary 
                    : Colors.grey,
              ),
              onPressed: () => provider.setShuffleMode(!provider.shuffleMode),
              tooltip: 'Shuffle',
            ),
            // Repeat button
            IconButton(
              icon: Icon(
                _getRepeatIcon(provider.repeatMode),
                color: provider.repeatMode != RepeatMode.off
                    ? Theme.of(context).colorScheme.primary 
                    : Colors.grey,
              ),
              onPressed: () {
                final nextMode = _getNextRepeatMode(provider.repeatMode);
                provider.setRepeatMode(nextMode);
              },
              tooltip: _getRepeatTooltip(provider.repeatMode),
            ),
            const SizedBox(width: 8),
          ],
        );
      },
    );
  }

  IconData _getRepeatIcon(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
        return Icons.repeat;
      case RepeatMode.all:
        return Icons.repeat;
      case RepeatMode.one:
        return Icons.repeat_one;
    }
  }

  String _getRepeatTooltip(RepeatMode mode) {
    switch (mode) {
      case RepeatMode.off:
        return 'Repeat Off';
      case RepeatMode.all:
        return 'Repeat All';
      case RepeatMode.one:
        return 'Repeat One';
    }
  }

  RepeatMode _getNextRepeatMode(RepeatMode current) {
    switch (current) {
      case RepeatMode.off:
        return RepeatMode.all;
      case RepeatMode.all:
        return RepeatMode.one;
      case RepeatMode.one:
        return RepeatMode.off;
    }
  }
}
