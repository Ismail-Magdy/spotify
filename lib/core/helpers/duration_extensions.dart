extension DurationFormat on Duration {
  /// Formats as m:ss, e.g. 5:33.
  String get mmss {
    final seconds = inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$inMinutes:$seconds';
  }
}
