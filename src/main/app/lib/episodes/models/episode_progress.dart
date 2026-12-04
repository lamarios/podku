import 'package:openapi/openapi.dart';

/// Progress ratio above which an episode is considered played.
const double playedThreshold = 0.95;

extension EpisodeProgress on Episode {
  double get progressPercent {
    return ((progress ?? 0) / (durationSeconds ?? 1).toDouble()).clamp(0, 1);
  }
}
