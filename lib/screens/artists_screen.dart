import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../models/song.dart';
import '../widgets/song_list_item.dart';

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, child) {
        final artists = provider.songs
            .map((s) => s.artist)
            .toSet()
            .toList()
          ..sort();

        if (artists.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_outline,
                  size: 64,
                  color: Colors.grey.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No artists found',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: artists.length,
          itemBuilder: (context, index) {
            final artist = artists[index];
            final artistSongs = provider.songs
                .where((s) => s.artist == artist)
                .toList();

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  child: Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(
                  artist,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${artistSongs.length} ${artistSongs.length == 1 ? 'song' : 'songs'}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ArtistDetailScreen(artist: artist, songs: artistSongs),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class ArtistDetailScreen extends StatelessWidget {
  final String artist;
  final List<Song> songs;

  const ArtistDetailScreen({
    super.key,
    required this.artist,
    required this.songs,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(artist),
      ),
      body: ListView.builder(
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          final provider = context.read<MusicProvider>();
          final isPlaying = provider.currentSong?.id == song.id && provider.isPlaying;
          
          return SongListItem(
            song: song,
            isPlaying: isPlaying,
            onTap: () => provider.playSong(song),
          );
        },
      ),
    );
  }
}
