import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/songs/song_catalogue.dart';
import 'package:gikuyu_app/screens/songs_screen.dart';

void main() {
  test('catalogue has twenty distinct artists and encoded Spotify searches', () {
    expect(gospelSongs, hasLength(20));
    expect(gospelSongs.map((s) => s.artist).toSet(), hasLength(20));
    for (final song in gospelSongs) {
      expect(song.spotifySearch.scheme, 'https');
      expect(song.spotifySearch.host, 'open.spotify.com');
      expect(song.spotifySearch.pathSegments, ['search', '${song.title} ${song.artist}']);
    }
    expect(gospelSongs.first.spotifySearch.toString(), 'https://open.spotify.com/search/Ngai%20Murathimi%20Ruth%20Wamuyu');
  });
  testWidgets('tap opens the expected search', (tester) async {
    Uri? opened;
    await tester.pumpWidget(MaterialApp(home: SongsScreen(openLink: (uri) async {
      opened = uri;
      return true;
    })));
    await tester.tap(find.text('Ngai Murathimi'));
    await tester.pumpAndSettle();
    expect(opened, gospelSongs.first.spotifySearch);
  });
  testWidgets('failed launch offers copy fallback', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SongsScreen(openLink: (_) async => false)));
    await tester.tap(find.text('Ngai Murathimi'));
    await tester.pumpAndSettle();
    expect(find.text('Copy link'), findsOneWidget);
  });
}
