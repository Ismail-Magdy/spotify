class LyricLineEntity {
  const LyricLineEntity({required this.text, required this.startTime});

  final String text;

  /// When the line starts, from the beginning of the audio.
  final Duration startTime;
}

class LyricsSectionEntity {
  const LyricsSectionEntity({required this.title, required this.lines});

  final String title;
  final List<LyricLineEntity> lines;
}

class LyricsEntity {
  const LyricsEntity({required this.songId, required this.sections});

  final String songId;
  final List<LyricsSectionEntity> sections;

  List<LyricLineEntity> get lines =>
      [for (final section in sections) ...section.lines];

  /// Index in [lines] of the line being sung at [position], or -1 before
  /// the first line.
  int activeLineIndex(Duration position) {
    final all = lines;
    for (var i = all.length - 1; i >= 0; i--) {
      if (position >= all[i].startTime) return i;
    }
    return -1;
  }
}
