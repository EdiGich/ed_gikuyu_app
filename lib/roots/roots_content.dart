// Mĩri ya Gĩkũyũ: the history and roots of the language, retold briefly for
// learners from Munyu (2016), chapters 1–3 and the sources it cites. Figures
// are given as that study reports them, with its sources named.

class RootsQuestion {
  const RootsQuestion(this.question, this.answer, this.wrong, this.why);
  final String question, answer, why;
  final List<String> wrong;
}

class RootsFact {
  const RootsFact(this.label, this.text);
  final String label, text;
}

class RootsSection {
  const RootsSection({required this.id, required this.title, required this.kikuyu,
    required this.paragraphs, this.facts = const [], required this.check});
  final String id, title, kikuyu;
  final List<String> paragraphs;
  final List<RootsFact> facts;
  /// One quick question at the end of the section.
  final RootsQuestion check;
}

class Dialect {
  const Dialect(this.name, this.where, {this.alsoCalled});
  final String name, where;
  final String? alsoCalled;
}

/// The seven dialects as Mutahi (1977) lists them.
const mutahiDialects = <Dialect>[
  Dialect('Kĩembu', 'Embu'),
  Dialect('Kĩmbeere', 'Mbeere and part of Kĩrĩnyaga'),
  Dialect('Gĩgĩcũgũ', 'Kĩrĩnyaga and Embu'),
  Dialect('Kĩndia', 'Kĩrĩnyaga'),
  Dialect('Kĩmathira', 'Nyeri, around Karatina'),
  Dialect('Northern', 'Nyeri and Mũrang\u2019a', alsoCalled: 'Kĩmũrang\u2019a or Kĩmetumi'),
  Dialect('Southern', 'Kiambu and Mũrang\u2019a', alsoCalled: 'Gĩkabete'),
];

const rootsSections = <RootsSection>[
  RootsSection(id: 'bantu', title: 'A Bantu language', kikuyu: 'Rũthiomi rwa Bantu',
    paragraphs: [
      'Gĩkũyũ belongs to the great Bantu family, the languages spoken across much of central, eastern and southern Africa. Its cousins include Kiswahili, Kĩembu and Kĩmĩrũ, which is why so many words feel familiar between them.',
      'In 1967 the linguist Malcolm Guthrie sorted the Bantu languages into zones. He placed Gĩkũyũ in Zone E, Group 50, and gave it the code E51.',
      'Louis Leakey (1959) went further: he suggested Gĩkũyũ may be one of the oldest Bantu languages, its grammar sitting close to proto-Bantu, the ancestor they all grew from. That is one scholar\u2019s idea, not a settled fact, but it is a proud one.',
    ],
    facts: [RootsFact('Family', 'Bantu'), RootsFact('Guthrie code', 'E51'), RootsFact('Zone', 'E, Group 50')],
    check: RootsQuestion('Which language family does Gĩkũyũ belong to?', 'Bantu', ['Nilotic', 'Cushitic', 'Semitic'],
      'Gĩkũyũ is Bantu, like Kiswahili. Luo, for example, is Nilotic.')),
  RootsSection(id: 'home', title: 'Where it is spoken', kikuyu: 'Kũrĩa kwarĩrio',
    paragraphs: [
      'Gĩkũyũ\u2019s heartland is central Kenya, around Mount Kenya (Kĩrĩnyaga): the counties of Kiambu, Nyeri, Mũrang\u2019a, Kĩrĩnyaga and Nyandarua.',
      'It is also spoken in Nairobi, across the Rift Valley and in towns everywhere the Agĩkũyũ have settled.',
      'The study cites the 2009 census, which counted about 6.6 million Agĩkũyũ, 16.9% of Kenyans and the largest community in the country. A 2014 estimate it quotes put the share at about 22%.',
    ],
    facts: [RootsFact('Heartland', 'Central Kenya'), RootsFact('Counties', 'Kiambu · Nyeri · Mũrang\u2019a · Kĩrĩnyaga · Nyandarua'), RootsFact('2009 census', '≈ 6.6 million')],
    check: RootsQuestion('Which county is part of the Gĩkũyũ heartland?', 'Nyandarua', ['Kisumu', 'Mombasa', 'Turkana'],
      'Nyandarua sits with Kiambu, Nyeri, Mũrang\u2019a and Kĩrĩnyaga in central Kenya.')),
  RootsSection(id: 'dialects', title: 'Many voices: the dialects', kikuyu: 'Mĩario',
    paragraphs: [
      'Gĩkũyũ does not sound the same on every ridge. In 1977 Mutahi counted seven dialects. The OLAC language archive lists five: Gĩcũgũ in northern Kĩrĩnyaga, Mathira around Karatina, Ndia in southern Kĩrĩnyaga, and the Northern and Southern dialects.',
      'That is why greetings shift as you travel. Remember Gĩchĩra from Kĩrĩnyaga, who says \u201cWokĩra atĩa?\u201d: neither way is wrong, they are just different ridges.',
      'The idioms in this app come from the Southern dialect: the researcher grew up in Mũrang\u2019a, and the elders she spoke with live in Kigumo.',
    ],
    check: RootsQuestion('The Southern dialect is also called\u2026', 'Gĩkabete', ['Kĩmetumi', 'Kĩmathira', 'Kĩmbeere'],
      'Southern is Gĩkabete. Kĩmetumi (or Kĩmũrang\u2019a) is the Northern dialect.')),
  RootsSection(id: 'elders', title: 'Elders, songs and memory', kikuyu: 'Athuuri na nyĩmbo',
    paragraphs: [
      'For generations, wisdom travelled by mouth. Elders, the \u201cpillars of wisdom\u201d, used idioms and proverbs (thimo) to warn, advise and teach, and ordinary people carried them on to their children.',
      'The study calls idioms ornaments that decorate the language. Its idioms came from the songs of Joseph Kamaru and Muigai wa Njoroge, from Inooro and Njata TV, and from group talks with elders.',
      'Proverbs are so well known that half is enough. Say \u201cNgemi ciumaga\u2026\u201d and listeners finish it: ngemi ciumaga na mũciĩ, ululations come from home. \u201cWega ũmaga na mũciĩ\u201d is the English \u201ccharity begins at home\u201d.',
      'A nice coincidence: the study was written by Jennifer Wanjiku Munyu. So a Wanjikũ gathered these idioms, and now a Wanjikũ is reading them.',
    ],
    check: RootsQuestion('What is the Gĩkũyũ word for proverbs?', 'Thimo', ['Nyĩmbo', 'Ng\u2019ano', 'Mĩtugo'],
      'Thimo are proverbs. Nyĩmbo are songs and ng\u2019ano are stories.')),
  RootsSection(id: 'idioms', title: 'How an idiom works', kikuyu: 'Ciugo',
    paragraphs: [
      'An idiom is a fixed group of words whose meaning differs from the words themselves. Change one word and the magic is gone: \u201ckuona na kanua\u201d (to see with the mouth) means to be amazed, but \u201ckuona na magego\u201d (with the teeth) means nothing at all.',
      'Some idioms are transparent: you can almost guess them, like \u201cKũraria mwaki\u201d, keeping a fire going all night, for unity. The fire is the warmth of togetherness, and the logs are the people. Others are opaque: no clue in the words, and you simply have to be told, like \u201cKũnyua kagera\u201d, swallowing a pebble, for coming away with nothing.',
      'Gĩkũyũ also has fixed expressions: \u201cNĩ ma\u201d (truly), \u201ckwaria ma\u201d (to speak the truth) and \u201cAtĩrĩrĩ!\u201d, which calls everyone to listen.',
    ],
    check: RootsQuestion('\u201cAtĩrĩrĩ!\u201d is used to\u2026', 'Call people to listen', ['Say goodbye', 'Count to ten', 'Give thanks'],
      'Atĩrĩrĩ is the attention-getter: listen, here it comes!')),
  RootsSection(id: 'new', title: 'A living language', kikuyu: 'Rũthiomi rũrĩ muoyo',
    paragraphs: [
      'Languages keep growing. Young speakers keep coining new idioms: \u201cgũcanũrwo\u201d (to be combed) for being told something, \u201ckũrũgĩra\u201d (to jump on it) for understanding, and \u201cgũte mbaũ\u201d (to lose a plank) for losing focus.',
      'Many elders do not know these, and nobody knows which will last. Some old idioms, like the ones about beehives, are fading as daily life changes.',
      'Every speaker who uses an idiom keeps it alive. That includes you.',
    ],
    check: RootsQuestion('Newer idioms such as \u201cgũcanũrwo\u201d are used mostly by\u2026', 'Young people', ['Elders', 'Visitors', 'Teachers only'],
      'The study found that newer idioms belong to the young, and many elders do not know them.')),
];

/// Extra questions for the Roots quiz game, on top of each section's check.
const rootsExtraQuestions = <RootsQuestion>[
  RootsQuestion('In Guthrie\u2019s classification, Gĩkũyũ\u2019s code is\u2026', 'E51', ['E55', 'J61', 'G42'],
    'Zone E, Group 50, number 1: E51.'),
  RootsQuestion('How many dialects did Mutahi (1977) count?', 'Seven', ['Five', 'Three', 'Twelve'],
    'Seven. The OLAC archive lists five.'),
  RootsQuestion('Kĩmathira is spoken around\u2026', 'Karatina', ['Kiambu', 'Embu town', 'Nyandarua'],
    'Mathira is Nyeri\u2019s dialect, around Karatina.'),
  RootsQuestion('OLAC places the Ndia dialect in\u2026', 'Southern Kĩrĩnyaga', ['Northern Kĩrĩnyaga', 'Kiambu', 'Karatina'],
    'Ndia is southern Kĩrĩnyaga; Gĩcũgũ is northern Kĩrĩnyaga.'),
  RootsQuestion('The Northern dialect is also called\u2026', 'Kĩmetumi', ['Gĩkabete', 'Kĩndia', 'Kĩmbeere'],
    'Kĩmetumi, or Kĩmũrang\u2019a.'),
  RootsQuestion('Someone says \u201ckuona na magego\u201d to mean shocked. What is wrong?', 'Idioms are fixed: only \u201ckuona na kanua\u201d works',
    ['Nothing, both are fine', 'It should be said in Kiswahili', 'Magego is a dialect word'],
    'Change a word in an idiom and the idiomatic meaning disappears.'),
  RootsQuestion('In \u201cKũraria mwaki\u201d (keeping fire all night), the firewood stands for\u2026', 'The people', ['The food', 'The rain', 'The elders\u2019 stool'],
    'Many logs keep a fire alive, and many people keep a community together.'),
  RootsQuestion('Whose songs supplied many of the study\u2019s idioms?', 'Joseph Kamaru and Muigai wa Njoroge',
    ['School textbooks', 'Newspaper crosswords', 'Radio adverts'],
    'Both musicians are famous for songs full of Gĩkũyũ idioms.'),
  RootsQuestion('Wanjikũ aces a quiz she never studied for. Which idiom fits her luck?', 'Kũringa mũkũyũ',
    ['Gũkama njogu', 'Kũnyua kagera', 'Gũtũnga nyoni njũru'],
    'She struck the fig tree: pure luck. (Next time, Wanjikũ, study anyway.)'),
  RootsQuestion('Who was said to use idioms most, as pillars of wisdom?', 'Elders', ['Children', 'Traders', 'Visitors'],
    'Idioms were mostly the elders\u2019 speech, carried on by everyone else.'),
  RootsQuestion('Leakey (1959) suggested Gĩkũyũ grammar is close to\u2026', 'Proto-Bantu', ['Latin', 'Old Arabic', 'Proto-Nilotic'],
    'Proto-Bantu is the reconstructed ancestor of the Bantu languages.'),
];

List<RootsQuestion> get allRootsQuestions => [for (final s in rootsSections) s.check, ...rootsExtraQuestions];

const rootsSource = 'Munyu, J. W. (2016). The Interpretation of Gĩkũyũ Idiomatic Expressions: A Cognitive Approach. '
  'MA project, University of Nairobi. It cites Guthrie (1967), Leakey (1959), Mutahi (1977), the OLAC archive, '
  'the 2009 Kenya census and the CIA World Factbook (2014).';
