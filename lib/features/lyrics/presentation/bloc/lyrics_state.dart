part of 'lyrics_cubit.dart';

sealed class LyricsState {
  const LyricsState();
}

final class LyricsLoading extends LyricsState {
  const LyricsLoading();
}

final class LyricsLoaded extends LyricsState {
  const LyricsLoaded(this.lyrics);

  final LyricsEntity lyrics;
}

final class LyricsError extends LyricsState {
  const LyricsError(this.message);

  final String message;
}
