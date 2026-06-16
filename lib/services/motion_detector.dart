import 'dart:math';

/// Motion segment detected from frame differencing.
class MotionSegment {
  final double startTime;
  final double endTime;
  const MotionSegment(this.startTime, this.endTime);
}

/// Detect serve candidates from frame difference scores.
///
/// Port of the POC-validated Python/TS algorithm:
/// 1. Find segments where score > threshold
/// 2. Merge segments with gap < mergeWindow (same rally)
/// 3. Filter segments shorter than minDuration (noise)
/// 4. Return segment start times as serve candidates
List<ServeCandidate> detectServes(
  List<MotionScore> scores, {
  double thresholdFactor = 0.3,
  double mergeWindow = 5.0,
  double minDuration = 0.5,
}) {
  if (scores.isEmpty) return [];

  final scoreValues = scores.map((s) => s.score).toList();
  final threshold = computeThreshold(scoreValues, factor: thresholdFactor);

  // Step 1: Find all motion segments
  final segments = <MotionSegment>[];
  bool inMotion = false;
  double startTime = 0;

  for (final s in scores) {
    if (s.score > threshold) {
      if (!inMotion) {
        startTime = s.timestamp;
        inMotion = true;
      }
    } else {
      if (inMotion) {
        segments.add(MotionSegment(startTime, s.timestamp));
        inMotion = false;
      }
    }
  }
  if (inMotion) {
    segments.add(MotionSegment(startTime, scores.last.timestamp));
  }

  // Step 2: Merge segments in the same rally (gap < mergeWindow)
  final merged = <MotionSegment>[];
  for (final seg in segments) {
    if (merged.isNotEmpty &&
        seg.startTime - merged.last.endTime < mergeWindow) {
      merged.last = MotionSegment(merged.last.startTime, seg.endTime);
    } else {
      merged.add(seg);
    }
  }

  // Step 3: Filter noise
  final valid = merged
      .where((seg) => seg.endTime - seg.startTime >= minDuration)
      .toList();

  // Step 4: Build candidates with confidence
  return valid.map((seg) {
    final duration = seg.endTime - seg.startTime;
    final confidence = min(1.0, duration / 5.0);
    return ServeCandidate(
      timestamp: (seg.startTime * 10).round() / 10.0,
      confidence: (confidence * 100).round() / 100.0,
    );
  }).toList();
}

/// Adaptive threshold: mean + factor * std
double computeThreshold(List<double> scores, {double factor = 0.3}) {
  if (scores.isEmpty) return 0;
  final mean = scores.reduce((a, b) => a + b) / scores.length;
  final variance =
      scores.map((s) => (s - mean) * (s - mean)).reduce((a, b) => a + b) /
          scores.length;
  return mean + factor * sqrt(variance);
}

/// A single frame difference score at a timestamp.
class MotionScore {
  final double timestamp;
  final double score;
  const MotionScore(this.timestamp, this.score);
}

/// A detected serve candidate.
class ServeCandidate {
  final double timestamp;
  final double confidence;
  const ServeCandidate({
    required this.timestamp,
    required this.confidence,
  });
}
