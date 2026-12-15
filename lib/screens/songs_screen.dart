import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../songs/song_catalogue.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SongsScreen extends StatelessWidget {
  const SongsScreen({super.key, this.openLink});

  // Optional injection permits testing without opening another app.
  final Future<bool> Function(Uri)? openLink;

  Future<void> _open(BuildContext context, GospelSong song) async {
    final uri = song.spotifySearch;
    try {
      final opened = await (openLink?.call(uri) ??
          launchUrl(uri, mode: LaunchMode.externalApplication));
      if (opened) return;
    } catch (_) {
      // Offer a copyable URL if no external handler is available.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Could not open Spotify. Copy the link to open it manually.'),
      action: SnackBarAction(label: 'Copy link', onPressed: () async {
        await Clipboard.setData(ClipboardData(text: uri.toString()));
      }),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nyĩmbo · Gospel Songs')),
    body: ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: gospelSongs.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Text('20 Gĩkũyũ gospel songs. Tap a song to search Spotify externally. Listening requires Spotify and may require internet access.');
        }
        final song = gospelSongs[index - 1];
        return SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          onTap: () => _open(context, song),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.music_note, color: AppColors.foreground(context, AppColors.green)),
            title: Text(song.title),
            subtitle: Text(song.artist),
            trailing: const Icon(Icons.open_in_new, semanticLabel: 'Open Spotify search'),
          ),
        );
      },
    ),
  );
}
