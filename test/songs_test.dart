import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/songs/song_catalogue.dart';
import 'package:gikuyu_app/screens/songs_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

/// A song title inside the list, not the song-of-the-day card.
Finder _inList(String title) => find.descendant(of: find.byKey(const Key('songs_list')), matching: find.text(title));

Future<void> _tapInList(WidgetTester tester, String title) async {
  await tester.scrollUntilVisible(_inList(title), 200, scrollable: find.byType(Scrollable).first);
  await tester.tap(_inList(title));
  await tester.pumpAndSettle();
}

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
    await _tapInList(tester, 'Ngai Murathimi');
    expect(opened, gospelSongs.first.spotifySearch);
  });
  testWidgets('failed launch offers copy fallback', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SongsScreen(openLink: (_) async => false)));
    await _tapInList(tester, 'Ngai Murathimi');
    expect(find.text('Copy link'), findsOneWidget);
  });
  testWidgets('song of the day changes daily and opens its search', (tester) async {
    Uri? opened;
    final day = DateTime(2026, 12, 22);
    final index = DateTime.utc(2026, 12, 22).difference(DateTime.utc(2020)).inDays % gospelSongs.length;
    await tester.pumpWidget(MaterialApp(home: SongsScreen(now: day, openLink: (uri) async {
      opened = uri;
      return true;
    })));
    final hero = find.byKey(const Key('song_of_the_day'));
    expect(find.descendant(of: hero, matching: find.text(gospelSongs[index].title)), findsOneWidget);
    await tester.tap(find.descendant(of: hero, matching: find.text('Search on Spotify')));
    await tester.pumpAndSettle();
    expect(opened, gospelSongs[index].spotifySearch);
  });
  for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, true)]) {
    testWidgets('songs page fits at ($width, $scale, dark: $dark)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: SongsScreen(openLink: (_) async => true),
      ));
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(_inList(gospelSongs.last.title), 300, scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }
}
