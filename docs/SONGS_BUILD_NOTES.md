# Gospel Songs source build

Base: original supplied Gikuyu_v1.6.0_Thimo_Review_and_Credits.zip. The previously discussed v1.7.0 source was not available. This archive is a songs-only enhancement, not a combined release: it does not contain the previously discussed idioms, supplementary vocabulary, moved Proverbs/Games row or stacked-card redesign. Existing features are retained.

The catalogue uses the 20 previously selected title/artist pairs, without audio, lyrics, accounts or API integration. Search links are generated locally. Individual Spotify results and playback have not been verified. Search/streaming availability depends on Spotify, the device and connectivity. The single new dependency `url_launcher` is needed because the original project only copied links. The existing lockfile is retained as a starting point; run `flutter pub get` to resolve the new dependency and update it before building.

This original archive does not include generated Android/iOS platform folders. Follow the original project setup instructions for target platforms as needed. Run `flutter pub get`, `flutter analyze`, `flutter test` and test Spotify opening on a device. Flutter/Dart SDK is unavailable in the packaging environment; no compilation or widget tests were executed here.
