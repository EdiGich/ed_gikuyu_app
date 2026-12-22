"""Build assets/curriculum/learner_path.json, the learner-facing curriculum.

Lessons are ordered by everyday usefulness, not by the grammar's chapters.
Every item records where it came from:
  source  - copied unchanged from a teaching card in study_content.json
  adapted - taken from a source card, with spelling or English cleaned up
  drafted - written for this curriculum (not in the grammar)
  asb     - from an African Storybook book (CC BY 4.0); the lesson carries its credit
Source items are looked up by their card key (slide key + '#' + card index), so
a typo in a key fails the build instead of shipping wrong content.

Run:  python tools/build_learner_path.py
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
STUDY = json.loads((ROOT / 'assets/lessons/study_content.json').read_text(encoding='utf-8'))
OUT = ROOT / 'assets/curriculum/learner_path.json'

CARDS = {}
for slide_key, cards in STUDY['slides'].items():
    for i, card in enumerate(cards):
        CARDS[f'{slide_key}#{i}'] = card


FOOTNOTE = re.compile(r'(?<=[^\W\d_])\d{1,2}(?=[\s,.;:!?)]|$)')


def S(key, k=None, e=None, note=None):
    """An item from a source card. Overriding k/e marks it as adapted."""
    if key not in CARDS:
        sys.exit(f'Unknown source card: {key}')
    card = CARDS[key]
    kikuyu = k if k is not None else card['form'].strip()
    english = e if e is not None else card.get('meaning', '').strip()
    status = 'adapted' if (k is not None or e is not None) else 'source'
    # The grammar's footnote numbers sometimes stick to words ("morning10.").
    unfooted = (FOOTNOTE.sub('', kikuyu), FOOTNOTE.sub('', english))
    if unfooted != (kikuyu, english):
        kikuyu, english = unfooted
        status = 'adapted'
    item = {'k': kikuyu, 'e': english, 'src': key, 'status': status}
    if note:
        item['note'] = note
    return item


def D(k, e, note=None):
    """An item written for this curriculum."""
    item = {'k': k, 'e': e, 'status': 'drafted'}
    if note:
        item['note'] = note
    return item


def A(k, e, note=None):
    """A page of an African Storybook book, as published (text only)."""
    item = {'k': k, 'e': e, 'status': 'asb'}
    if note:
        item['note'] = note
    return item


def ASB(book_id, title, author, translators, year, english_title, english_id, changes):
    """Credit for an African Storybook book, as its back cover gives it."""
    return {
        'title': title,
        'author': author,
        'translators': translators,
        'publisher': 'African Storybook',
        'copyright': f'© African Storybook Initiative {year}',
        'licence': 'CC BY 4.0',
        'licenceUrl': 'https://creativecommons.org/licenses/by/4.0/',
        'url': f'https://www.africanstorybook.org/reader.php?id={book_id}',
        'englishTitle': english_title,
        'englishUrl': f'https://www.africanstorybook.org/reader.php?id={english_id}',
        'changes': changes,
    }


ASB_CHANGES = ('Text only; illustrations not included. ĩ and ũ restored where the published text '
               'used look-alike letters; one item per page. English from the book\'s English edition, '
               'adjusted where the Gĩkũyũ translation differs.')


def L(id, title, objective, tip, items, credit=None):
    lesson = {'id': id, 'title': title, 'objective': objective, 'tip': tip, 'items': items}
    if credit:
        lesson['credit'] = credit
    return lesson


def U(id, title, kikuyu, level, icon, blurb, lessons):
    return {'id': id, 'title': title, 'titleKikuyu': kikuyu, 'level': level, 'icon': icon,
            'blurb': blurb, 'lessons': lessons}


UNITS = [
    U('greetings', 'Greetings', 'Ngeithi', 'Starter', 'waving_hand',
      'Say hello, ask how someone is, introduce yourself and say goodbye.', [
        L('greetings-hello', 'Hello, how are you?', 'Greet someone and answer when you are greeted.',
          'Gĩkũyũ greetings ask about wellbeing. "Wĩ mwega?" is said to one person and "Mũrĩ ega?" to a group. '
          'In the morning people ask how you woke up: "Wokĩra atĩa?"', [
            D('Wĩ mwega?', 'Are you well? (to one person)'),
            D('Ĩĩ, ndĩ mwega.', 'Yes, I am well.'),
            D('Mũrĩ ega?', 'Are you well? (to several people)'),
            D('Ĩĩ, twĩ ega.', 'Yes, we are well.'),
            D('Ũhoro waku?', 'How are you? (lit. your news?)'),
            D('Nĩ mwega.', 'It is good. (I am fine.)'),
            D('Ũrokĩra atĩa?', 'Good morning. (lit. how did you wake up?)',
              'Some speakers, like Gĩchĩra from Kĩrĩnyaga, say "Wokĩra atĩa?" instead. To them "Ũrokĩra atĩa?" '
              'sounds like "how are you waking up?" (Present continuous tense): what you ask someone who has just startled you awake 😂.'),
            D('Ndokĩra wega.', 'I woke up well.'),
          ]),
        L('greetings-names', 'Names and introductions', 'Ask someone’s name and say who you are.',
          'To ask a name, say "Wĩtagwo atĩa?" (how are you called?). Answer "Njĩtagwo…" (I am called…). '
          '"Ndĩ…" means "I am…": "Ndĩ mwarimũ" is "I am a teacher".', [
            D('Wĩtagwo atĩa?', 'What is your name? (lit. how are you called?)'),
            D('Njĩtagwo Wanjikũ.', 'My name is Wanjikũ. (lit. I am called Wanjikũ.)'),
            D('Rĩĩtwa rĩakwa nĩ Kamau.', 'My name is Kamau.'),
            S('6.2.1:1#0'),
            S('6.2.1:2#0'),
            S('4.2:7#0'),
            S('4.2:14#0'),
            S('6.2.1:4#0'),
          ]),
        L('greetings-goodbye', 'Yes, no, thank you and goodbye', 'Answer yes or no, say thank you and take your leave.',
          'When you leave, say "Tigwo na wega" (stay well). The person staying says "Thiĩ na wega" (go well).', [
            S('C:51#0', k='Ĩĩ', e='Yes'),
            S('6.3:16#0', k='Aca', e='No'),
            D('Nĩ wega.', 'Thank you. (lit. it is good)'),
            D('Nĩ ngatho nyingĩ.', 'Thank you very much.'),
            D('Tigwo na wega.', 'Goodbye. (lit. stay well, said by the one leaving)'),
            D('Thiĩ na wega.', 'Goodbye. (lit. go well, said to the one leaving)'),
            D('Tũgacemania.', 'See you. (lit. we will meet)'),
          ]),
      ]),
    U('sounds', 'Sounds & spelling', 'Mĩgambo', 'Starter', 'record_voice_over',
      'Read and say Gĩkũyũ words correctly, including the letters ĩ, ũ and ng’.', [
        L('sounds-vowels', 'The seven vowels', 'Tell ĩ from i and ũ from u when you read.',
          'Gĩkũyũ has seven vowels: a, e, i, ĩ, o, u, ũ. The ĩ is between "i" and "e", and ũ is between "u" and "o". '
          'Swapping them changes the word: ini is "liver" but -inĩ means "in".', [
            S('1.2.1:1#0'), S('1.2.1:1#1', e='in, at, by'), S('1.2.2:1#0'), S('1.2.2:1#1'),
            S('1.2.1:1#4'), S('1.2.3:1#7'), S('1.2.3:1#10'), S('1.2.3:1#6'),
          ]),
        L('sounds-nasals', 'mb, nd, nj and ng’', 'Say words that begin with mb, nd, nj, ng and ng’.',
          'mb, nd, nj and ng are said as one sound at the start of a word. ng’ (with the apostrophe) is the "ng" in "singer"; '
          'ng without it is the "ng" in "finger". ngima is "corn meal" but ng’ima is "complete".', [
            S('1.1.1:4#0'), S('1.1.1:8#0'), S('1.1.1:5#4'), S('1.1.1:5#5'),
            S('1.1.5:1#2'), S('1.1.3:1#1'), S('1.1.2:1#4'), S('1.1.1:5#2'),
          ]),
        L('sounds-th-c-r', 'th, c and r', 'Say th, c and r the Gĩkũyũ way.',
          'th is the soft "th" in "this". c sounds like "sh" (cukari, sugar). r is a quick tap of the tongue. '
          'There is no l, s, f, v, z or p in ordinary Gĩkũyũ words.', [
            S('1.1.1:7#3'), S('1.1.5:1#5'), S('1.1.1:8#3'), S('2.1.1:1#17'),
            S('1.1.1:8#5'), S('1.1.3:1#2'), S('2.1.1:1#0'),
          ]),
        L('sounds-long', 'Long vowels', 'Hear and write long vowels, which change meaning.',
          'A doubled vowel is held longer, and it makes a different word: nda is "belly" but ndaa is "louse"; '
          'tha is "sympathy" but thaa is "clock" or "hour".', [
            S('1.2.6:1#6'), S('1.2.6:1#7', k='ndaa'),
            S('1.2.6:1#4'), S('1.2.6:1#5', k='thaa', e='clock, hour'),
            S('1.2.6:1#8'), S('1.2.6:1#9', k='kũũra', e='run away'),
            S('1.2.6:1#12'), S('1.2.6:1#13', k='kuura', e='rain (to rain)'),
          ]),
      ]),
    U('people', 'People & family', 'Andũ a mũciĩ', 'Starter', 'groups',
      'Talk about people, your family and what people do.', [
        L('people-people', 'People', 'Name people around you: person, child, woman, man.',
          'Words for people usually start with mũ- for one and a- for many: mũndũ (person), andũ (people).', [
            S('2.1.1.1:3#0'),
            S('2.2.4.1:11#0', k='mwana, ciana', e='child, children'),
            S('2.2.2:4#0', k='mũtimia', e='woman'),
            S('7.2.1:6#0', k='mũthuri', e='man, husband'),
            D('mũirĩtu, airĩtu', 'girl, girls'),
            S('2.1.1.7:3#0'),
            S('2.1.1.1:2#0'),
            S('4.1:4#0'),
          ]),
        L('people-family', 'Family', 'Name the people in your family.',
          'Maitũ means "mother" (and also "our"). Baba is "father". Mama is an uncle on the mother’s side, and tata an aunt on the father’s side.', [
            S('1.1.4:1#3'),
            S('E:3#0', k='baba', e='father'),
            S('1.1.2:1#1'),
            S('2.1.1:1#2'),
            D('mũrũ, ariũ', 'son, sons'),
            D('cũcũ', 'grandmother'),
            D('guka', 'grandfather'),
            D('mũrũ wa maitũ', 'my brother (lit. son of my mother)'),
            D('mwarĩ wa maitũ', 'my sister (lit. daughter of my mother)'),
            S('5.3:1#0'),
          ]),
        L('people-jobs', 'What people do', 'Say what you and others do: teacher, farmer, student.',
          'Use "ndĩ" for "I am" and "nĩ" for "he/she is": "Ndĩ mũrutwo" (I am a student), "Wanjirũ nĩ mwarimũ" (Wanjirũ is a teacher).', [
            S('4.2:3#0', k='mwarimũ, arimũ', e='teacher, teachers'),
            S('B:2#0', k='mũrĩmi', e='farmer'),
            S('E:3#0', k='mũborithi', e='police officer'),
            S('7.3.8:1#0', k='mũrutwo, arutwo', e='student, students'),
            S('4.2:7#0'),
            S('4.2:14#0'),
            D('Ndĩ mũrutwo.', 'I am a student.'),
            D('Baba nĩ mũrĩmi.', 'My father is a farmer.'),
          ]),
      ]),
    U('numbers', 'Numbers & time', 'Gũtara na thaa', 'Starter', 'tag',
      'Count, use numbers with things and tell the time.', [
        L('numbers-1-10', 'Counting 1 to 10', 'Count from one to ten.',
          'These are the forms you use when counting aloud and for the hours of the clock. '
          'With nouns, the number takes a prefix that matches the noun (next lesson).', [
            S('F:36#0', k='ĩmwe', e='one'),
            D('igĩrĩ', 'two'),
            S('C:28#0', k='ithatũ', e='three'),
            S('2.2.4.1:9#0', k='inya', e='four'),
            S('C:33#0', k='ithano', e='five'),
            D('ithathatũ', 'six'),
            S('2.2.4.1:1#12', k='mũgwanja', e='seven'),
            S('F:22#0', k='inyanya', e='eight'),
            S('2.2.4.1:1#1', k='kenda', e='nine'),
            S('2.2.4.1:1#3', k='ikũmi', e='ten'),
          ]),
        L('numbers-things', 'Counting things', 'Say how many of something there are.',
          'The number comes after the noun and matches it: mwana ũmwe (one child), matũ matatũ (three ears). '
          '"ikũmi na…" is "ten and…": ikũmi na kĩmwe is eleven.', [
            S('2.2.4.1:11#0'), S('2.2.4.1:12#0'), S('C:29#0'),
            S('C:30#0', k='gĩkombe kĩmwe kĩa mbembe'),
            S('2.2:7#0'), S('2.2.4.1:14#0'), S('2.2.4.1:15#0'),
          ]),
        L('numbers-big', 'Tens, hundreds and thousands', 'Say numbers above ten.',
          'mĩrongo means "tens": mĩrongo ĩrĩ is twenty. igana is a hundred (magana for hundreds) and ngiri is a thousand.', [
            S('2.2.4.1:7#0'),
            S('2.2.4.1:1#7', k='igana, magana', e='hundred, hundreds'),
            S('2.2.4.1:8#0'),
            S('2.2.4.1:1#11', e='thousand'),
            S('2.2.4.1:9#0'), S('2.2.4.1:13#0'), S('2.2.4.1:18#0'), S('2.2.4.1:17#0'),
          ]),
        L('numbers-order', 'First, second, last', 'Put things in order.',
          '"ya mbere" means "the first", "ya mũthia" means "the last". For other places use "ga/wa" + the number: kagui ga kerĩ (the second puppy).', [
            S('2.2.4.2:3#0'), S('2.2.4.2:5#0'), S('2.2.4.2:6#0'), S('2.2.4.2:7#0'),
          ]),
        L('numbers-time', 'Telling the time', 'Ask and tell the time of day.',
          'Gĩkũyũ hours are counted from sunrise at six: thaa ĩmwe is seven o’clock, thaa ithatũ is nine o’clock and thaa inya is ten. '
          'kĩroko is the morning.', [
            S('1.2.6:1#5', k='thaa', e='hour, o’clock'),
            S('F:3#0'),
            S('F:7#0', k='thaa inya', e='ten o’clock'),
            S('F:15#0'),
            S('F:22#0'),
            S('F:23#0', k='thaa inyanya na robo', e='a quarter past two'),
            S('F:30#0'),
            S('C:51#0', k='nuthu ithaa', e='half an hour'),
          ]),
      ]),
    U('body-animals', 'Body & animals', 'Mwĩrĩ na nyamũ', 'Starter', 'pets',
      'Name parts of the body and common animals, and say one or many.', [
        L('body-parts', 'The body', 'Name parts of the body.',
          'Many body words have a different start in the plural: gũtũ (ear) becomes matũ (ears), guoko (arm) becomes moko (arms).', [
            S('2.1.1.9:2#0'), S('2.1.1.9:3#0'), S('2.1.1.9:4#0'), S('1.1.4:1#2'),
            S('2.1.1:1#15'), S('1.1.3:1#0'), S('1.2.3:1#10'), S('1.1.1:5#2'),
            S('A:21#0', k='kĩongo', e='head'), S('1.1.1:8#3'),
          ]),
        L('animals-names', 'Animals', 'Name common animals.',
          'Many animal names start with n-: mbũri (goat), ngui (dog), ngũkũ (chicken). Their plural looks the same.', [
            S('1.1.1:4#0'), S('4.2:2#0', k='ngui', e='dog'), S('A:5#0', k='kagui', e='puppy, little dog'),
            S('7.2.1:7#0', k='ngũkũ', e='chicken'), S('1.1.1:8#0'), S('8.3.1:2#0', k='nyau', e='cat'),
            S('1.1.1:5#0'), S('1.1.1:1#3'), S('1.1.1:8#1'), S('A:11#0', k='kĩũra, ciũra', e='frog, frogs'),
            S('2.1.1.5:5#0'), S('1.1.4:1#0'), S('2.1.1.6:3#0'),
          ]),
        L('animals-sentences', 'Animals in sentences', 'Say simple things about animals.',
          '"nĩ" means "is": ngui nĩ nyamũ (a dog is an animal). "ĩrĩ" tells where it is: ngui ĩrĩ nja (the dog is outside).', [
            S('4.2:9#0'), S('4.4:7#0'), S('6.3:6#0'), S('7.2.1:7#0'),
            S('8.3.1:2#0', e='The cat saw the chicken (today).'), S('A:25#0'),
          ]),
        L('nouns-one-many', 'One and many', 'Make nouns plural.',
          'Gĩkũyũ nouns come in groups, and each group changes its start for the plural: mũ- → a- for people (mũndũ, andũ), '
          'mũ- → mĩ- (mũtĩ, mĩtĩ), rĩ-/i- → ma- (ihũa, mahũa), kĩ-/gĩ- → i- (kĩrĩma, irĩma) and ka- → tũ- for small things (kahiu, tũhiu).', [
            S('2.1.1.1:3#0'), S('2.1.1.2:3#0', k='mwaki, mĩaki'), S('2.1.1.2:2#0'),
            S('2.1.1.3:4#0', k='rĩĩtwa, marĩĩtwa'), S('2.1.1.3:2#0'),
            S('2.1.1:1#8', k='kĩrĩma, irĩma', e='mountain, mountains'),
            S('2.1.1.4:3#0'), S('2.1.1.7:2#0'), S('2.1.1.6:2#0'), S('2.1.4.1:3#0'),
          ]),
      ]),
    U('food-home', 'Food & home', 'Irio na mũciĩ', 'Starter', 'restaurant',
      'Talk about food, drink, the things in your home and how to cook a Gĩkũyũ dish.', [
        L('food-words', 'Food and drink', 'Name everyday food and drink.',
          'irio means "food" in general. Many foods come in the ma- group: marigũ (bananas), maĩ (water).', [
            S('C:3#0', k='irio', e='food'), S('1.1.2:1#4'), S('C:7#0', k='mboco', e='beans'),
            S('C:4#0', k='mbembe', e='maize, corn'), S('1.1.2:1#8'), S('C:20#0', k='marigũ', e='bananas'),
            S('C:21#0', k='waru', e='potatoes'), S('F:5#0', k='ũcũrũ', e='porridge'),
            S('3.4.3:3#0', k='iria', e='milk'), S('5.2.1:6#0', k='maĩ', e='water'),
            S('2.1.1:1#17'), S('4.7.4:1#0', k='kahũa', e='coffee'), S('C:67#0', k='cumbĩ', e='salt'),
            S('E:15#0', k='mĩcere', e='rice'),
          ]),
        L('home-things', 'Around the home', 'Name things in and around the house.',
          'mũciĩ is "home" and nyũmba is "house". Add -inĩ to say "in/on/at": metha-inĩ (on the table).', [
            S('4.4:6#0', k='mũciĩ', e='home'), S('4.1:4#0', k='nyũmba', e='house'),
            S('4.4:3#0', k='mũrango', e='door'), S('4.4:1#0', k='metha', e='table'),
            S('2.2.2:3#0', k='gĩtĩ', e='chair'), S('4.4:2#0', k='gĩkombe', e='cup'),
            S('2.1.1.5:3#0'), S('1.2.2:1#0'), S('1.1.1:7#3'),
            S('4.5:5#0', k='ngari', e='car'), S('3.2.3:7#0', k='mũithikiri', e='bicycle'),
            S('4.6:7#0', k='benjũ', e='pencil'), S('A:28#0', k='ndoo', e='bucket'),
          ]),
        L('food-talk', 'Talking about food', 'Say what you like, what there is and what you ate.',
          '"nĩ irio njega mũno" means "it is very good food". "nĩkũrĩ" means "there is" and "gũtirĩ" means "there is no".', [
            S('C:2#0'), S('C:75#0'), S('7.2.3:1#0', k='nĩndĩrambĩrĩrie kũrĩa'),
            S('5.1.2:12#0'), S('F:5#0'), S('6.3:18#0'), S('6.3:19#0'), S('3.4.3:3#0'),
          ]),
        L('food-mataha', 'Cooking mataha', 'Follow a short recipe in Gĩkũyũ.',
          'Recipes use "ũga-" for "then you…": ũgacamũkia (then you boil), ũgaita maĩ (then you pour out the water).', [
            S('C:5#0'), S('C:7#0'), S('C:12#0'), S('C:20#0'), S('C:29#0'), S('C:33#0'), S('C:16#0'),
            S('C:37#0'),
          ]),
      ]),
    U('being-where', 'Being, where & having', 'Ndĩ, harĩ na ndĩ na', 'Basics', 'place',
      'Say what something is, where it is, and what you have.', [
        L('being-is', 'Is and is not', 'Say what something is or is not.',
          'nĩ means "is" and ti means "is not": ngui nĩ nyamũ (a dog is an animal), mbembe ti nyamũ (corn is not an animal). '
          'For yourself use ndĩ (I am).', [
            S('4.2:7#0'), S('4.2:9#0'), S('4.2:10#0'), S('4.3:8#0'),
            S('4.3:9#0'), S('4.3:7#0'), S('2.2.1.1:5#0'), S('2.2.1.5:1#0'),
          ]),
        L('being-location', 'Where things are', 'Say where someone or something is.',
          'Add -inĩ to a place to mean "in, on, at": metha-inĩ (on the table), mũrango-inĩ (by the door). '
          'The word before it agrees with the subject: ndĩ (I am), ũrĩ (you are), ĩrĩ (it is).', [
            S('4.4:1#0'), S('4.4:2#0'), S('4.4:3#0'), S('4.4:6#0'), S('4.4:7#0'),
            S('4.1:4#0'), S('4.4:5#0'), S('4.7.3:3#0', k='nĩngoragwo ndĩ mũciĩ'),
          ]),
        L('being-position', 'On, under, behind, next to', 'Describe position more exactly.',
          'Position words come first and link with "of": igũrũ rĩa metha (on top of the table), rungu rũa metha (under the table).', [
            S('2.2.6.2:5#0'), S('2.2.6.2:1#0'), S('2.2.6.2:3#0'), S('2.2.6.2:6#0'), S('2.2.6.2:2#0'),
            S('5.3:4#0'), S('5.3:5#0'), S('A:39#0'),
          ]),
        L('being-having', 'Having, and "there is"', 'Say what you have and what is there.',
          '"ndĩ na" is "I have" and "tũrĩ na" is "we have". "harĩ" and "nĩkũrĩ" mean "there is"; "gũtirĩ" means "there is no".', [
            S('4.5:9#0'), S('6.3:20#0'), S('4.5:11#0'), S('4.6:7#0'),
            S('6.3:18#0'), S('6.3:19#0'),
            S('A:73#0', k='kwarĩ na mĩtĩ mĩingĩ na mahuti maingĩ'),
          ]),
      ]),
    U('questions', 'Questions', 'Ciũria', 'Basics', 'help_outline',
      'Ask who, what, where, when, why, how and which, and ask yes/no questions.', [
        L('questions-who-what', 'Who? What?', 'Ask who someone is and what something is.',
          'ũ means "who" and kĩĩ means "what". They usually go at the end: Nĩwe ũ? (who are you?), Gĩkĩ nĩ kĩĩ? (what is this?).', [
            S('6.2:1#0'), S('6.2:1#1'), S('6.2.1:1#0'), S('6.2.1:4#0'),
            S('6.2.2:1#0'), S('6.2.2:2#0'), S('6.2.1:9#0'),
          ]),
        L('questions-where-when', 'Where? When?', 'Ask where something is and when something happens.',
          'kũ means "where": Wathiĩ kũ? (where are you going?). rĩ means "when": Wathire rĩ? (when did you go?).', [
            S('6.2:1#3'), S('6.2:1#2'), S('6.2.4:5#0'), S('6.2.4:2#0'),
            S('6.2.4:1#0'), S('6.2.3:1#0'), S('6.2.3:3#0'),
          ]),
        L('questions-why-how', 'Why? How? How many? Which? Whose?', 'Ask for reasons, ways, amounts and choices.',
          'nĩkĩ is "why", atĩa is "how", -igana is "how many", -rĩkũ is "which" and -aũ is "whose".', [
            S('6.2:1#5'), S('6.2:1#6'), S('6.2.5:3#0'), S('6.2.6:4#0'),
            S('6.2.7:2#0'), S('6.2.8:2#0'), S('6.2.9:2#0'),
          ]),
        L('questions-yes-no', 'Yes/no questions', 'Ask and answer yes/no questions.',
          'A statement becomes a question by its rising tone. Add "kana?" or "nĩguo?" to mean "right?". Answer ĩĩ (yes) or aca (no).', [
            S('6.1.1:2#0'), S('6.1.2:1#0'), S('6.1.2:2#0'), S('6.1.1:4#0'),
            S('6.1.2:5#0'), S('6.1.2:7#0', e='You (all) have cooked, right?'), S('6.3:16#0'),
          ]),
      ]),
    U('actions', 'Everyday actions', 'Mawĩra ma o mũthenya', 'Basics', 'directions_run',
      'Give commands, say what is happening now and what you usually do.', [
        L('actions-commands', 'Commands', 'Tell someone to do something.',
          'The plain verb is a command to one person: ina! (sing!), thiĩ! (go!). Add -i or -ai for a group: thiĩi! (you all go!).', [
            S('6.4:1#0'), S('6.4:2#0'), S('6.4:3#0'), S('6.4:8#0'), S('6.4:5#0'),
            S('3.6:2#0'), S('3.6:3#0', e='stand up!'), S('3.4.4:1#0'), S('3.3.1:9#0'),
            D('ikara thĩ!', 'sit down!'),
          ]),
        L('actions-now', 'Happening now', 'Say what is happening right now.',
          '"nĩ-…-ra-" marks an action going on now: nĩndĩroka (I am coming), nĩmaraina (they are singing).', [
            S('3.2.4:4#0'), S('3.4.7.5:1#0'), S('5.1.2:1#0'), S('3.4.7.1:1#0', k='nĩndĩrathambĩra'),
            S('6.3:6#0'), S('5.2.1:14#0'), S('5.2.1:15#0'), S('3.5:3#0'),
          ]),
        L('actions-habits', 'Every day: habits', 'Say what you usually do.',
          'The ending -aga means "usually": nĩnjũkaga (I come, usually), nĩainaga (she sings, usually).', [
            S('3.2.4:3#0'), S('3.2.2:1#0'), S('5.1.2:6#0'), S('3.3:1#0'),
            S('4.7.2:1#0', k='nĩngoragwo ndĩ cukuru'), S('6.2.6:1#0', e='How do you usually catch a frog?'),
          ]),
        L('actions-for-someone', 'Doing things for someone', 'Say you do something for or to someone.',
          'Adding -ĩr-/-er- to a verb means "for/to someone": gũra (buy) → gũrĩra (buy for), tũma (send) → tũmĩra (send to).', [
            S('5.2.1:12#0'), S('5.2.1:13#0'), S('3.4.6:3#0'), S('3.4.6:4#0'),
            S('3.4.7.1:2#0'), S('5.2.1:10#0'),
          ]),
      ]),
    U('time', 'Past & future', 'Ira, ũmũthĩ na rũciũ', 'Basics', 'schedule',
      'Talk about earlier today, yesterday, long ago and what will happen.', [
        L('time-words', 'Words for time', 'Use everyday time words.',
          'ũmũthĩ is "today", ira is "yesterday" and rũciũ is "tomorrow". Gĩkũyũ verbs also show whether something happened today, yesterday or earlier.', [
            S('D:19#0', k='ũmũthĩ', e='today'), S('1.2.3:1#7'), D('rũciũ', 'tomorrow'),
            S('F:3#0', k='kĩroko', e='morning'), D('hwaĩ-inĩ', 'evening'),
            S('2.2.4.2:7#0', k='ũtukũ', e='night'), S('A:8#0', k='mũthenya', e='day, daytime'),
            S('2.2.4.1:13#0', k='mwaka, mĩaka', e='year, years'), S('C:31#0', k='rĩu', e='now'),
            S('D:2#0', k='tene', e='long ago'),
          ]),
        L('time-today', 'Earlier today', 'Say what happened earlier today.',
          'The ending -ire, with no -ra-, is used for something that happened earlier today: nĩainire (she sang), Wonire kĩĩ? (what did you see?).', [
            S('3.4.7.4:2#0'), S('3.2.7:1#0'), S('3.4.3:3#0'), S('6.2.2:2#0'),
            S('8.3.1:4#0'), S('5.3:3#0'), S('8.1:5#0'),
          ]),
        L('time-yesterday', 'Yesterday', 'Say what happened yesterday.',
          '-ra- with -ire marks yesterday: mũtimia nĩararugire irio (the woman cooked food yesterday).', [
            S('5.1.2:12#0'), S('5.2.1:12#0'), S('7.3.4:5#0'), S('4.4:5#0'),
            S('4.2:5#0'), S('7.2:2#0'),
          ]),
        L('time-long-ago', 'Long ago and in stories', 'Talk about the more distant past.',
          '-a- with -ire marks before yesterday: mbembe nĩciakũrire (the corn grew). Stories often begin "Nĩkwarĩ…" (there was…).', [
            S('4.3:4#0'), S('3.2.2.2:7#0'), S('B:3#0'), S('G:2#0'), S('B:4#0'), S('D:2#0'),
          ]),
        L('time-future', 'What will happen', 'Say what will happen later today.',
          '-kũ-/-gũ- marks "will": nĩũgũka (you will come), nĩakũina (she will sing).', [
            S('6.3:2#0'), S('6.3:4#0'), S('3.4.7.4:1#0'), S('3.2.2.2:5#0'),
            S('7.2.1:6#0'), S('6.2.3:3#0'),
          ]),
        L('time-my-day', 'My day', 'Describe your day in order.',
          '"nda-" starts each step of a day told in order: ndacoka ndanyua ũcũrũ (then I drank porridge), ndahaica mbathi (then I got on the bus).', [
            S('F:3#0'), S('F:5#0'), S('F:8#0'), S('F:19#0', k='ndathiĩ nja.'), S('F:26#0'), S('F:27#0'), S('F:31#0'),
          ]),
      ]),
    U('negation', 'Saying no', 'Kũrega', 'Basics', 'block',
      'Say that something is not so, did not happen or will not happen.', [
        L('negation-not', 'Not', 'Make a sentence negative.',
          'ti means "is not". On verbs, the negative starts with nd- for I/you/he/she (ndaroka, he is not coming) and ti- for others (matigũka, they will not come).', [
            S('6.3:15#0'), S('6.3:16#0'), S('4.3:7#0'), S('4.2:8#0'), S('3.2.3:2#0'),
            S('6.3:3#0'), S('6.3:5#0'), S('6.3:7#0'), S('6.3:19#0'), S('4.3:2#0'),
          ]),
      ]),
    U('describing', 'Describing', 'Gũtaarĩria', 'Building', 'palette',
      'Describe colour, size and quality, and say whose something is.', [
        L('describe-colours', 'Colours', 'Name colours.',
          'Colour words follow the noun: rangi mũtune (red colour), nyama ndune (red meat). Some colours use "ya/ga": mbuku ya ngirini (a green book).', [
            S('8.2:3#0'), S('8.2:4#0'), S('8.2:5#0'), S('8.2:13#0'), S('8.2:14#0'), S('8.2:15#0'),
          ]),
        L('describe-size', 'Big, small, good, beautiful', 'Describe what something is like.',
          'Describing words follow the noun and take its prefix: kĩrĩma kĩnene (a big mountain), mahũa manene (big flowers).', [
            S('4.3:8#0'), S('2.2:7#0'), S('2.2.2:3#0'), S('2.2.2:4#0'),
            S('2.2.1.5:3#0'), S('C:75#0'), S('2.2.5:6#0'), S('2.2.5:5#0'),
          ]),
        L('describe-this-mine', 'This, that, my, your', 'Point to things and say whose they are.',
          '"maya" means "these" and "makwa" means "my" for ma- words: mahũa maya makwa (these flowers of mine). wakwa is "my" and waku "your" for mũ- words.', [
            S('2.2:6#0'), S('2.2.3:4#0'), S('2.2.3:5#0'), S('2.2.1.3:4#0'),
            S('2.2.1.3:6#0'), S('2.2.1.3:5#0'), S('6.2.1:4#0'), S('6.2.9:2#0'),
          ]),
        L('describe-all-some', 'All, some, many, another', 'Talk about quantities.',
          '-othe means "all" (yothe, mothe), -ingĩ "many", -mwe "some" and -ngĩ "another".', [
            S('2.2.5:1#0'), S('2.2:10#0'), S('2.2.5:2#0'), S('2.2.5:3#0'),
            S('2.2.5:6#0'), S('B:38#0'), S('A:47#0'),
          ]),
      ]),
    U('joining', 'Joining ideas', 'Kũnyitithania', 'Building', 'account_tree',
      'Link ideas with and, but, because, so that, if, before and after.', [
        L('joining-and-but', 'And, but, or, because', 'Join two ideas.',
          'na is "and/with", no is "but", kana is "or" and tondũ is "because".', [
            S('1.1.1:5#3', e='and, with'), S('1.1.2:1#7'), S('C:9#0', k='kana', e='or'),
            S('C:60#0', k='tondũ', e='because'),
            S('C:60#0', k='nĩ irio njega mũno tondũ ikoragwo na protein'),
            S('5.3:1#0'), S('C:33#0'),
          ]),
        L('joining-so-that', 'So that, in order to', 'Say why someone does something.',
          'nĩguo and nĩgetha mean "so that". A verb with kũ-/gũ- (kũona, to see) also means "in order to".', [
            S('7.3.4:3#0'), S('7.3.4:5#0'), S('7.3.4:4#0'),
          ]),
        L('joining-if', 'If and even if', 'Talk about conditions.',
          '-ngĩ- in a verb means "if": ũngĩenda (if you love). onakorwo means "even if".', [
            S('7.3.6:1#0'), S('7.3.6:2#0'), S('7.3.5:1#0'), S('7.3.5:4#0'),
          ]),
        L('joining-before-after', 'Before, after, while', 'Put events in time order.',
          '-ta- / -tana- means "before" (atanona, before he found), -kĩ- means "while" (ũkĩrĩa, while you eat).', [
            S('7.3.1.1:3#0'), S('7.3.1.2:2#0'), S('7.3.1.3:1#0'), S('7.3.7:3#0'), S('C:19#0'),
          ]),
        L('joining-said-that', 'Saying what someone said or thought', 'Report what someone said, heard or remembered.',
          'atĩ means "that": aiguire atĩ… (she heard that…).', [
            S('7.2:3#0', k='Wambũi nĩararirikanire atĩ Njamba nĩarathire.'),
            S('7.2.1:4#0', k='mũtimia aiguire atĩ mũthuri nĩakũiya ngũkũ.'),
            S('7.2.3:3#0', k='Wangware nĩerĩgĩrĩire gũthoma mbuku.'),
            S('7.2.2:1#0', k='nĩngwendete Wangware athambĩre.'),
          ]),
      ]),
    U('stories', 'Stories', 'Ng’ano', 'Stories', 'menu_book',
      'Short stories to read line by line: three from African Storybook, then four about Wambũi and her sister Wairimũ.', [
        # --- African Storybook (CC BY 4.0). Text as published, ĩ/ũ restored. ---
        L('story-asb-i-love', 'Nĩ nyendete (I love)', 'Read a short story about the things a child loves.',
          '"Nĩ nyendete…" means "I love…". Add tondũ (because) to say why: nĩ nyendete thukuru, tondũ… (I love school, because…).', [
            A('Nĩ nyendete gũthaka mũbira. Nyendete gũthaka mũbira na Theuri, Njeru na Ben.',
              'I love to play football. I love to play football with Theuri, Njeru and Ben.'),
            A('Nĩ nyendete mami wakwa. Nĩ atumaga theke.', 'I love my mum. She makes me laugh.'),
            A('Nĩ nyendete Ngai, tondũ nĩanyũmbire.', 'I love God, because God created me.'),
            A('Nĩ nyendete thukuru, tondũ arimũ mathomithagia ũrĩa njagĩrĩirwo nĩ kumenya.',
              'I love school, because the teachers teach me what I need to know.'),
            A('Nĩ nyendete gũthaka na magui, tondũ nĩ mwago.', 'I love to play with dogs, because it is fun.'),
            A('Nĩ nyendete mĩthenya ya gũciarwo, tondũ nĩngũngũagĩra.', 'I love birthdays, because I like to celebrate.'),
            A('Na nĩ ndĩ endete tondũ…', 'And I love myself because…'),
            A('…tondũ… nĩ njĩkaga!', '…because… I do!'),
          ], credit=ASB('33859', 'Nĩ nyendete', 'Patience M', ['Elizabeth Mboche', 'George Maina'], 2019,
                        'I love', '33738', ASB_CHANGES)),
        L('story-asb-dennis-dog', 'Ngui ya Dennis (Dennis’s dog)', 'Read a funny story about a friend’s new dog.',
          'The story moves with -kĩ- / -gĩ- ("and then"): akĩnjĩta (then he called me), ĩgĩkũha (then it barked).', [
            A('Mũrata wakwa Dennis ũrĩa tũriganĩtie akĩnjĩta. “Ũka wone ngui yakwa njerũ,” Dennis akiuga.',
              'My friend Dennis from next door called me. “Come and see my new dog,” said Dennis.'),
            A('Ngui yarĩ na maroro mairũ na mũtwe mũnene. Ĩkĩmakia! Ngĩigua guoya taĩngĩnũma.',
              'The dog had black spots and a big head. It frightened me! I was afraid it would bite me.'),
            A('Tũgĩthiĩ gũceria ngui, niĩ na Dennis.', 'We took the dog for a walk, Dennis and me.'),
            A('Ngui ĩkĩinia mũting’oe.', 'The dog wagged its tail.'),
            A('Ĩgĩkũha!', 'It barked!'),
            A('Ĩgĩthugamĩra iratũ ciakwa! Hiiii!', 'Then it peed on my shoes! Yuck!'),
            A('Dennis akĩoya gathangũ akĩhura mathugamo ma ngui.', 'Dennis took a tissue and wiped off the dog’s pee.'),
            A('O hau ngĩmenya Dennis nĩ mũrata mwega.', 'Then I knew that Dennis was a good friend.'),
          ], credit=ASB('33860', 'Ngui ya Dennis', 'Merdi K', ['Anne Kamau', 'Mary Kimaru'], 2019,
                        'Dennis’s dog', '33721', ASB_CHANGES)),
        L('story-asb-two-dogs', 'Ngui ciakwa igĩrĩ nyendete (My lovely dogs)', 'Read a child’s story about two puppies.',
          'Ndaciceragia (I used to walk them) and nindacithambagia (I used to wash them): -ci- means "them" for ngui, and -aga for what used to happen.', [
            A('Maitũ andeheire twana twa ngui twiri. Twari tũthaka mũno!', 'My mum got me two puppies. They were so cute!'),
            A('Ngitũhe maritwa: Royalty na Blackie.', 'I named them Royalty and Blackie.'),
            A('Royalty yari njiririru ta mũtumia wa mũthamaki. Blackie nayo yari ngui njirũ na njuiri ndaihu.',
              'Royalty was brown and like a queen. Blackie was a black dog with long hair.'),
            A('Ndaciceragia omũthenya ndoima cukuru.', 'I used to walk them every day when I came from school.'),
            A('Mahinda kwa mahinda nindacithambagia. Royalty nĩ kũra oraga!', 'Sometimes I would wash them myself. Royalty would always run away!'),
            A('Nitwathamiire nyũmba, inĩ ya ngorofa. Gũtirĩ mũndũ wetikiritwo kũiga ngui kũu.',
              'Then we moved to a flat. Nobody was allowed to keep dogs there.'),
            A('Kwogwo, twatigire mũihwa Blackie na Royalty. Kĩroko kĩmwe nĩndeciririe gũthiĩ gũcerera ngui ciakwa.',
              'So we left Blackie and Royalty with my cousin. One morning, I decided to visit my dogs.'),
            A('Nĩndakorire Blackie nĩyorire, nayo Royalty yarĩ iki. Nindaiguire ũru mũno ngoroinĩ yakwa.',
              'I found that Blackie was lost, and Royalty was alone. I felt very sad in my heart.'),
          ], credit=ASB('33861', 'Ngui ciakwa igĩrĩ nyendete', 'Priscilla K', ['Elizabeth Nyambura', 'Rufus Githinji'], 2019,
                        'My lovely dogs', '33740', ASB_CHANGES)),

        # --- Wambũi and Wairimũ: written for this app. Wambũi (7) tells the stories;
        #     Wairimũ (10) is her older sister. Each story reuses earlier units. ---
        L('story-wambui-market', 'Wambũi at the market', 'Follow Wambũi to the market and count what her mum buys.',
          'Uses units 1–6: names, family, numbers and food. Rĩrĩa means "when": rĩrĩa twacokire mũciĩ (when we got back home).', [
            D('Njĩtagwo Wambũi. Ndĩ na mĩaka mũgwanja.', 'My name is Wambũi. I am seven years old.'),
            D('Wairimũ nĩ mwarĩ wa maitũ. Arĩ na mĩaka ikũmi.', 'Wairimũ is my sister. She is ten years old.'),
            D('Ũmũthĩ tũrathiĩ thoko na maitũ.', 'Today we are going to the market with mum.'),
            D('Maitũ nĩoire kĩondo.', 'Mum took a basket.'),
            D('Thoko-inĩ, kwarĩ na andũ aingĩ mũno.', 'At the market there were very many people.'),
            D('Maitũ nĩagũrire marigũ ikũmi na ikombe ithatũ cia mboco.', 'Mum bought ten bananas and three cups of beans.'),
            D('Wairimũ akĩũria, “Nyanya icio ndune nĩ cigana?”', 'Wairimũ asked, “How much are those red tomatoes?”'),
            D('Mwendia akiuga, “Nĩ thiringi mĩrongo ĩtano.”', 'The seller said, “They are fifty shillings.”'),
            D('Maitũ akĩgũra nyanya ithano.', 'So mum bought five tomatoes.'),
            D('Niĩ ngĩkuua marigũ, nake Wairimũ agĩkuua mboco.', 'I carried the bananas, and Wairimũ carried the beans.'),
            D('Rĩrĩa twacokire mũciĩ, maitũ akĩruga irio njega mũno.', 'When we got back home, mum cooked very good food.'),
            D('Nĩ ngatho, maitũ!', 'Thank you, mum!'),
          ]),
        L('story-wambui-goat', 'Mbũri ĩrĩ kũ? (Where is the goat?)', 'Help Wambũi and Wairimũ find their goat.',
          'Uses units 5, 7 and 8: animals, places and questions. ĩrĩ kũ? means "where is it?" for words like mbũri.', [
            D('Gwitũ nĩtũrĩ na mbũri njerũ.', 'At home we have a white goat.'),
            D('Kĩroko kĩmwe, mbũri ndĩarĩ ho.', 'One morning, the goat was not there.'),
            D('Wairimũ akĩnjũria, “Wambũi, mbũri ĩrĩ kũ?”', 'Wairimũ asked me, “Wambũi, where is the goat?”'),
            D('Ngĩmũcookeria, “Ndiũĩ!”', 'I answered her, “I don’t know!”'),
            D('Tũgĩcaria nyũmba-inĩ, no mbũri ndĩarĩ nyũmba.', 'We searched in the house, but the goat was not in the house.'),
            D('Tũgĩcaria rungu rwa metha. Tũkĩona nyau!', 'We looked under the table. We found a cat!'),
            D('Tũkĩũria cũcũ, “Cũcũ, wonire mbũri?”', 'We asked grandma, “Grandma, did you see the goat?”'),
            D('Cũcũ akiuga, “Aca, ndinamĩona.”', 'Grandma said, “No, I haven’t seen it.”'),
            D('Tũkiuma nja. Tũkĩigua, “Mbeee!”', 'We went outside. We heard, “Mbeee!”'),
            D('Mbũri yarĩ mũgũnda-inĩ, ĩkĩrĩa mbembe cia baba!', 'The goat was in the field, eating dad’s maize!'),
            D('Baba akĩrakara mũno, no ithuĩ tũgĩtheka.', 'Dad got very angry, but we laughed.'),
            D('Rĩu mbũri ĩrĩ mũciĩ na ĩkenete.', 'Now the goat is at home, and it is happy.'),
          ]),
        L('story-wambui-school', 'Mũthenya wa cukuru (A school day)', 'Follow Wambũi’s school day by the clock.',
          'Uses units 4, 9 and 10. Gĩkũyũ hours count from six: thaa ĩmwe is seven o’clock, thaa igĩrĩ is eight and thaa thita is twelve.', [
            D('Ũmũthĩ njũkĩrire thaa ĩmwe kĩroko.', 'Today I woke up at seven in the morning.'),
            D('Ngĩthamba ũthiũ, ngĩnyua ũcũrũ.', 'I washed my face and drank porridge.'),
            D('Niĩ na Wairimũ tũgĩthiĩ cukuru na magũrũ.', 'Wairimũ and I walked to school.'),
            D('Tũkinyire cukuru thaa igĩrĩ.', 'We arrived at school at eight o’clock.'),
            D('Mwarimũ witũ etagwo Njoroge.', 'Our teacher is called Njoroge.'),
            D('Nĩatũrutire gũtara nyamũ: ngui ĩmwe, mbũri igĩrĩ, ngũkũ ithatũ.',
              'He taught us to count animals: one dog, two goats, three chickens.'),
            D('Thaa thita, tũkĩrĩa irio na tũgĩthaka mũbira.', 'At twelve o’clock we ate and played football.'),
            D('Hwaĩ-inĩ, tũgĩcoka mũciĩ.', 'In the evening we went back home.'),
            D('Maitũ akĩnjũria, “Ũthomire kĩĩ ũmũthĩ?”', 'Mum asked me, “What did you learn today?”'),
            D('Ngĩmũcookeria, “Nĩthomire gũtara nyamũ!”', 'I answered her, “I learned to count animals!”'),
            D('Rũciũ nĩngathiĩ cukuru o rĩngĩ.', 'Tomorrow I will go to school again.'),
          ]),
        L('story-wambui-grandma', 'Gũthiĩ kwa cũcũ (Visiting grandma)', 'Read about a trip to grandma’s, with plans, “if” and greetings.',
          'Uses units 1, 10, 11 and 13. -ka- is for later days (nĩtũgathiĩ, we will go), and -ngĩ- is for "if" (mbura ĩngĩura, if it rains).', [
            D('Rũciũ nĩtũgathiĩ kwa cũcũ.', 'Tomorrow we will go to grandma’s.'),
            D('Cũcũ aikaraga cagi, hakuhĩ na kĩrĩma.', 'Grandma lives in the countryside, near a mountain.'),
            D('Wairimũ akiuga, “Mbura ĩngĩura, tũtigathiĩ.”', 'Wairimũ said, “If it rains, we won’t go.”'),
            D('Maitũ akiuga, “Onakorwo mbura ĩngĩura, nĩtũgathiĩ!”', 'Mum said, “Even if it rains, we will go!”'),
            D('Kĩroko, gũtiarĩ na mbura.', 'In the morning there was no rain.'),
            D('Tũkĩhaica mbathi thaa ithatũ.', 'We got on the bus at nine o’clock.'),
            D('Cũcũ nĩakenire mũno rĩrĩa atuonire.', 'Grandma was very happy when she saw us.'),
            D('Akiuga, “Mũrĩ ega, ciana ciakwa?”', 'She said, “Are you well, my children?”'),
            D('Tũkĩmũcookeria, “Ĩĩ, twĩ ega!”', 'We answered, “Yes, we are well!”'),
            D('Cũcũ nĩatũrugĩire mũkimo na nyama.', 'Grandma cooked us mũkimo and meat.'),
            D('Hwaĩ-inĩ, cũcũ nĩatũganĩire rũgano.', 'In the evening, grandma told us a story.'),
            D('Rĩrĩa twathiaga, tũkiuga, “Tigwo na wega, cũcũ!”', 'When we were leaving, we said, “Goodbye, grandma!”'),
            D('Nake akiuga, “Thiĩi na wega, ciana ciakwa. Tũgacemania!”', 'And she said, “Go well, my children. See you!”'),
          ]),
      ]),
]

CLEAN = re.compile(r'\s+')


def finish():
    ids = set()
    for n, unit in enumerate(UNITS, 1):
        unit['number'] = n
        assert unit['id'] not in ids, unit['id']
        ids.add(unit['id'])
        for lesson in unit['lessons']:
            assert lesson['id'] not in ids, lesson['id']
            ids.add(lesson['id'])
            seen = set()
            items = []
            for item in lesson['items']:
                item['k'] = CLEAN.sub(' ', item['k']).strip()
                item['e'] = CLEAN.sub(' ', item['e']).strip()
                assert item['k'] and item['e'], (lesson['id'], item)
                if item['k'] in seen:
                    continue  # the same form twice in one lesson
                seen.add(item['k'])
                items.append(item)
            lesson['items'] = items
            assert len(items) >= 3, lesson['id']
            # Grammar sections the lesson draws from: used for related practice questions.
            lesson['sources'] = sorted({i['src'].split(':')[0] for i in items if 'src' in i})
            lesson['tipStatus'] = 'drafted'
    return {
        'version': 1,
        'title': 'Gĩkũyũ learning path',
        'note': 'Generated by tools/build_learner_path.py. Edit the builder, not this file.',
        'units': UNITS,
    }


if __name__ == '__main__':
    data = finish()
    OUT.write_text(json.dumps(data, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
    lessons = [l for u in UNITS for l in u['lessons']]
    items = [i for l in lessons for i in l['items']]
    count = {s: sum(1 for i in items if i['status'] == s) for s in ('source', 'adapted', 'drafted', 'asb')}
    print(f'{len(UNITS)} units, {len(lessons)} lessons, {len(items)} items: {count}')
