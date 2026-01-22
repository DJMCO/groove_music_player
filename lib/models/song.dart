class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String? albumArt;
  final String path;
  final int duration;
  final int? year;
  final String? lyricsPath; // Path to .lrc file
  final String? coverArtPath; // Path to cover image file

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.albumArt,
    required this.path,
    required this.duration,
    this.year,
    this.lyricsPath,
    this.coverArtPath,
  });

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id']?.toString() ?? '',
      title: map['title'] ?? 'Unknown Title',
      artist: map['artist'] ?? 'Unknown Artist',
      album: map['album'] ?? 'Unknown Album',
      albumArt: map['albumArt'],
      path: map['path'] ?? '',
      duration: map['duration'] ?? 0,
      year: map['year'],
      lyricsPath: map['lyricsPath'],
      coverArtPath: map['coverArtPath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'albumArt': albumArt,
      'path': path,
      'duration': duration,
      'year': year,
      'lyricsPath': lyricsPath,
      'coverArtPath': coverArtPath,
    };
  }
}
