import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../songs/song_catalogue.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';

/// Nyĩmbo: a song of the day, then every song in one rounded list.
/// Tapping a song opens a Spotify search; the app does not play music itself.
class SongsScreen extends StatelessWidget {
  const SongsScreen({super.key, this.openLink, this.now});

  // Optional injection permits testing without opening another app.
  final Future<bool> Function(Uri)? openLink;
  /// The date that picks the song of the day; defaults to today.
  final DateTime? now;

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
  Widget build(BuildContext context) {
    final d = now ?? DateTime.now();
    final day = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2020)).inDays;
    final todayIndex = day % gospelSongs.length;
    final muted = AppColors.adapt(context, AppColors.muted);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          ScreenHeader(
            eyebrow: 'Nyĩmbo · Gospel songs',
            title: 'Songs to sing along to.',
            subtitle: '${gospelSongs.length} Gĩkũyũ gospel songs.',
          ),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(LucideIcons.info, size: 16, color: muted),
            const SizedBox(width: 8),
            Expanded(child: Text('Tapping a song opens a Spotify search. Listening needs Spotify and may need internet.',
              style: TextStyle(color: muted, fontSize: 12.5, height: 1.4))),
          ]),
          const SizedBox(height: 18),
          _SongOfTheDay(song: gospelSongs[todayIndex], index: todayIndex,
            onTap: () => _open(context, gospelSongs[todayIndex])),
          const SizedBox(height: 26),
          const KenteHeading('All songs'),
          const SizedBox(height: 12),
          _SongList(onTap: (song) => _open(context, song)),
        ],
      ),
    );
  }
}

class _SongOfTheDay extends StatelessWidget {
  const _SongOfTheDay({required this.song, required this.index, required this.onTap});
  final GospelSong song;
  final int index;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TexturedCard(
        key: const Key('song_of_the_day'),
        colors: AppPalettes.pick(index),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const IconBubble(LucideIcons.music, onDark: true, size: 46),
            const SizedBox(width: 12),
            Expanded(child: Text('SONG OF THE DAY', style: TextStyle(color: Colors.white.withValues(alpha: .8),
              fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6))),
          ]),
          const SizedBox(height: 18),
          Text(song.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontSize: 26)),
          const SizedBox(height: 4),
          Text(song.artist, style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 15)),
          const SizedBox(height: 20),
          ArrowPillButton(onDark: true, label: 'Search on Spotify', onPressed: onTap),
        ]),
      );
}

/// Every song in one rounded card, divided by thin lines.
class _SongList extends StatelessWidget {
  const _SongList({required this.onTap});
  final void Function(GospelSong) onTap;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final line = AppColors.adapt(context, AppColors.line);
    return Container(
      key: const Key('songs_list'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .30 : .07), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: AppColors.adapt(context, AppColors.surface),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < gospelSongs.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: 72, color: line),
            _SongRow(song: gospelSongs[i], index: i, onTap: () => onTap(gospelSongs[i])),
          ],
        ]),
      ),
    );
  }
}

class _SongRow extends StatelessWidget {
  const _SongRow({required this.song, required this.index, required this.onTap});
  final GospelSong song;
  final int index;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true, label: '${song.title}, ${song.artist}. Search on Spotify',
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              _LetterCircle(letter: song.title.characters.first.toUpperCase(), colors: AppPalettes.pick(index)),
              const SizedBox(width: 14),
              Expanded(child: ExcludeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(song.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 1),
                Text(song.artist, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
              ]))),
              const SizedBox(width: 8),
              const ArrowCircle(color: AppColors.green, size: 30),
            ]),
          ),
        ),
      );
}

/// The song's first letter in a small circle of one of the card colours.
class _LetterCircle extends StatelessWidget {
  const _LetterCircle({required this.letter, required this.colors});
  final String letter;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: Container(
        width: 44, height: 44, alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)),
        child: Text(letter, textScaler: TextScaler.noScaling,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ));
}
