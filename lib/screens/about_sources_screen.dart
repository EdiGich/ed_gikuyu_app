import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../onboarding/welcome.dart';
import '../widgets/common.dart';

class AboutSourcesScreen extends StatelessWidget {
  const AboutSourcesScreen({super.key});

  static const repository = 'https://github.com/EdiGich/ed_gikuyu_app';
  static const grammar = 'https://www.ruf.rice.edu/~reng/kik/sketch.pdf';
  static const africanStorybook = 'https://www.africanstorybook.org/';
  static const proverbResearch = 'https://afriprov.tangaza.ac.ke/tag/gikuyu/';
  static const idiomResearch = 'https://erepository.uonbi.ac.ke/';
  static const proverbCollection = 'https://africanmanners.wordpress.com/2012/07/07/gikuyu-proverbs-1000-in-total/';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About & sources')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const ScreenHeader(eyebrow: 'Gĩkũyũ learning app', title: 'About this project',
        subtitle: 'Offline-first learning and preservation of Gĩkũyũ language and culture.'),
      Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(
        key: const Key('about_welcome_tour'),
        icon: const Icon(Icons.auto_awesome_outlined), label: const Text('Replay the welcome tour'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (route) =>
          WelcomeScreen(onDone: () => Navigator.of(route).pop()))))),
      const SizedBox(height: 16),
      _Credit(title: 'Project repository', description: 'GitHub · EdiGich / ed_gikuyu_app', url: repository),
      const SizedBox(height: 16),
      Text('Learning material & research', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      _Credit(title: 'A Basic Sketch Grammar of Gĩkũyũ (2015)',
        description: 'Robert Englebretson (editor), with Wambũi Mũringo Wa-Ngatho (language consultant). Rice Working Papers in Linguistics, Vol. VI. Source of the offline grammar and learning material. The publication states CC BY-NC 3.0 Unported; attribution and noncommercial conditions apply.', url: grammar),
      const SizedBox(height: 12),
      _Credit(title: 'African Storybook',
        description: 'Three Gĩkũyũ stories in the Stories unit, text only, under CC BY 4.0 (© African Storybook Initiative 2019): “Nĩ nyendete” by Patience M, translated by Elizabeth Mboche and George Maina; “Ngui ya Dennis” by Merdi K, translated by Anne Kamau and Mary Kimaru; “Ngui ciakwa igĩrĩ nyendete” by Priscilla K, translated by Elizabeth Nyambura and Rufus Githinji. Look-alike letters were restored to ĩ and ũ; each story shows its full credit and changes.', url: africanStorybook),
      const SizedBox(height: 12),
      _Credit(title: 'Wambũi and Wairimũ stories',
        description: 'Four Stories-unit stories, the greetings and some everyday words were written for this app and are marked as drafted in the curriculum until a native speaker confirms them.', url: repository),
      const SizedBox(height: 12),
      _Credit(title: 'African Proverbs, Sayings and Stories',
        description: 'Tangaza University-hosted resource for Gĩkũyũ proverb research and documented cultural context. Research reference, not a claim of permission or endorsement.', url: proverbResearch),
      const SizedBox(height: 12),
      _Credit(title: 'Traditional proverb research collection',
        description: 'African Manners, Gikuyu Proverbs (1000 in Total), 2012. Additional research reference for the proposed collection; original traditional knowledge belongs to the Agĩkũyũ community. Individual provenance for the original app collection was not recorded.', url: proverbCollection),
      const SizedBox(height: 12),
      _Credit(title: 'Gĩkũyũ idioms (Ciugo) and Roots of Gĩkũyũ',
        description: 'Jennifer Wanjiku Munyu (2016), The Interpretation of Gĩkũyũ Idiomatic Expressions: A Cognitive Approach. MA project, University of Nairobi. The idioms page and the idiom challenge select from its collection, and the Roots page and quiz retell its history of the language and dialects (citing Guthrie 1967, Leakey 1959, Mutahi 1977, OLAC and the 2009 census). The collection which draws on songs by Joseph Kamaru and Muigai wa Njoroge, Inooro and Njata TV, and group discussions. Meanings are retold briefly in this app\u2019s own words; diacritics were restored, and a few explicit items were left out. Research reference, not a claim of permission or endorsement.',
        url: idiomResearch),
      const SizedBox(height: 12),
      _Credit(title: 'Spotify · Gĩkũyũ gospel songs', description: 'External song searches by title and performing artist. Music and recordings remain with their respective rights holders. No lyrics or audio are bundled, and no endorsement or affiliation is implied.', url: 'https://open.spotify.com/'),
      const SizedBox(height: 16),
      const Text('With respect and gratitude to the Agĩkũyũ community, language speakers, elders and researchers who preserve and share Gĩkũyũ knowledge.'),
    ]),
  );
}

class _Credit extends StatelessWidget {
  const _Credit({required this.title, required this.description, required this.url});
  final String title, description, url;

  @override
  Widget build(BuildContext context) => SurfaceCard(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8), Text(description), const SizedBox(height: 8),
      SelectableText(url),
      TextButton.icon(icon: const Icon(Icons.copy), label: const Text('Copy link'), onPressed: () async {
        await Clipboard.setData(ClipboardData(text: url));
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied. Open it in your browser.')));
      }),
    ],
  ));
}
