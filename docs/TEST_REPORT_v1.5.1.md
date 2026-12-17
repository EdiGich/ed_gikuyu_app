# v1.5.1+7: Audio visibility correction

The audio manifest has zero entries. Home now conditionally renders both the audio card and its spacer only when a non-empty validated pack is ready. No recording or new proverb interpretation was added. All 100 proverb entries retain their original fields. Conversational usage explanations remain pending source/speaker review.

Static gate and original asset verification: see `tools/verify_v150.py`. Added Dart coverage for empty, loading, error and populated states in `test/v150_adaptive_test.dart`. Flutter SDK is unavailable; device acceptance and Dart tests are pending. Confirm on Home that no pronunciation entry appears with the empty pack; later test with a reviewed pack. Original screenshot status unchanged.
