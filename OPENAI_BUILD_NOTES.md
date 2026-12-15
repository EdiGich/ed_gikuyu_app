# Optional OpenAI tutor — v1.6.2+10

Based on the delivered v1.6.1 Gospel Songs source archive. All previous baseline assets are retained. This is not the cumulative v1.8.0 release.

1. Run `flutter pub get` (the inherited Songs release added url_launcher).
2. Run `flutter analyze` and `flutter test` on a Flutter-equipped machine.
3. Open Mũrutani settings, save a personal OpenAI API key and optionally test the connection (billable).
4. Select OpenAI in the tutor engine dropdown. Auto remains Gemini/offline; provider selection is session-only as before. Offline reference needs no key. Generated lessons and AI practice still require Gemini.

Default model: gpt-4o-mini; build-time override `--dart-define=OPENAI_TUTOR_MODEL=...` must be a Chat Completions model supporting JSON mode and max_completion_tokens. Access depends on the user's API project. No credentials included. Requests use HTTPS and separate secure storage, with store=false, bounded context and existing citation validation. Direct mobile keys carry exposure risk; use a secure backend for distribution. See https://help.openai.com/en/articles/5112595-best-practices-for-api-key-safety.

Validation: archive integrity and baseline comparison only. Flutter/Dart SDK and live API credentials unavailable; compilation, tests and device behavior not verified. Added mock-transport tests for later execution. No new dependencies.
