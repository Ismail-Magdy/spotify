import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/features/lyrics/domain/entities/lyrics_entity.dart';
import 'package:spotify/features/lyrics/domain/use_cases/get_lyrics_usecase.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

part 'lyrics_state.dart';

class LyricsCubit extends Cubit<LyricsState> {
  LyricsCubit(this._getLyricsUsecase) : super(const LyricsLoading());

  final GetLyricsUsecase _getLyricsUsecase;

  Future<void> load(SongEntity song) async {
    final current = state;
    if (current is LyricsLoaded && current.lyrics.songId == song.id) return;

    emit(const LyricsLoading());
    final result = await _getLyricsUsecase(song);
    result.fold(
      (failure) => emit(LyricsError(failure.message)),
      (lyrics) => emit(LyricsLoaded(lyrics)),
    );
  }

  @override
  void emit(LyricsState state) {
    if (!isClosed) super.emit(state);
  }
}
