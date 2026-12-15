/// Locally bundled search catalogue. Titles are search terms, not track IDs.
class GospelSong {
  const GospelSong(this.title, this.artist);
  final String title;
  final String artist;

  Uri get spotifySearch => Uri(
    scheme: 'https',
    host: 'open.spotify.com',
    pathSegments: ['search', '$title $artist'],
  );
}

const gospelSongs = <GospelSong>[
  GospelSong('Ngai Murathimi', 'Ruth Wamuyu'),
  GospelSong('Njira Ciaku', 'Sammy Irungu'),
  GospelSong('Mwaki', 'Shiru wa GP'),
  GospelSong('Kirathimo', 'Grace Mwai'),
  GospelSong('Githi Tiwe Ngai', 'Phyllis Mbuthia'),
  GospelSong('Ngai Ndungiiriria', 'Jane Muthoni'),
  GospelSong('Murangiri', 'Paul Mwai'),
  GospelSong('Irathimo Ciakwa', 'Ben Githae'),
  GospelSong('Ngai Kihoti', "Charles King'ori"),
  GospelSong('Mawiko', 'ND Githuka'),
  GospelSong('Aya Mahana Mwathani Wao', 'Anastasia Karanja'),
  GospelSong('Ruriri Rurathime', 'Loise Kim'),
  GospelSong('Ngai Wa Ngai Ciothe', 'Edith Wairimu'),
  GospelSong('Ngai Muriithi', 'Muigai wa Njoroge'),
  GospelSong('Utugi', 'Hellen Muthoni'),
  GospelSong('Ni Thakame', 'Joy Janet'),
  GospelSong('Kiriro', 'Allan Aaron'),
  GospelSong('Nginyukagia', 'Kayamba Africa'),
  GospelSong('Hari Wee', 'Bitty Wamaitha'),
  GospelSong('Gatheri Original', 'John Ndungu'),
];
