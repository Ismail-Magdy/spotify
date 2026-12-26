import 'package:spotify/features/lyrics/domain/entities/lyrics_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

abstract class LyricsLocalDataSource {
  Future<LyricsEntity> getLyrics(SongEntity song);
}

/// Mock lyrics so the screen works out of the box. Real song lyrics are
/// copyrighted, so these are original placeholder lines, timed to fill the
/// 30-second previews. Swap this class for a licensed lyrics API later:
/// nothing above the data layer needs to change.
class MockLyricsLocalDataSource implements LyricsLocalDataSource {
  static const Duration _previewLength = Duration(seconds: 30);

  @override
  Future<LyricsEntity> getLyrics(SongEntity song) async {
    final sections = <(String, List<String>)>[
      (
        "( Verse 1 )",
        [
          "City lights are fading slow",
          "Headphones on, I let it go",
          "Every beat a little louder",
          "Every step a little bolder",
          "Turn it up and feel the glow",
        ],
      ),
      (
        "( Chorus )",
        [
          "This is ${song.title}, play it again",
          "Sing it loud with all your friends",
          "Hold the moment, don't let go",
          "Lose yourself inside the flow",
        ],
      ),
      (
        "( Verse 2 )",
        [
          "Morning comes but I'm still here",
          "Every note is crystal clear",
          "Close my eyes and press repeat",
          "Let the rhythm move my feet",
        ],
      ),
    ];

    final lineCount = sections.fold(0, (sum, s) => sum + s.$2.length);
    final step = _previewLength ~/ lineCount;
    var lineIndex = 0;

    return LyricsEntity(
      songId: song.id,
      sections: [
        for (final (title, lines) in sections)
          LyricsSectionEntity(
            title: title,
            lines: [
              for (final text in lines)
                LyricLineEntity(text: text, startTime: step * lineIndex++),
            ],
          ),
      ],
    );
  }
}
