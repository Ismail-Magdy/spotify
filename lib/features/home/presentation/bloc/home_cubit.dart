import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/use_cases/get_featured_song_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_new_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_playlist_songs_usecase.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetNewSongsUsecase getNewSongsUsecase,
    required GetPlaylistSongsUsecase getPlaylistSongsUsecase,
    required GetFeaturedSongUsecase getFeaturedSongUsecase,
  }) : _getNewSongsUsecase = getNewSongsUsecase,
       _getPlaylistSongsUsecase = getPlaylistSongsUsecase,
       _getFeaturedSongUsecase = getFeaturedSongUsecase,
       super(const HomeLoading());

  final GetNewSongsUsecase _getNewSongsUsecase;
  final GetPlaylistSongsUsecase _getPlaylistSongsUsecase;
  final GetFeaturedSongUsecase _getFeaturedSongUsecase;

  Future<void> load() async {
    emit(const HomeLoading());
    final (newSongs, playlistSongs, featured) = await (
      _getNewSongsUsecase(),
      _getPlaylistSongsUsecase(),
      _getFeaturedSongUsecase(),
    ).wait;

    // Only fail the whole page when there's nothing at all to show.
    if (newSongs.isLeft() && playlistSongs.isLeft()) {
      emit(HomeError(_messageOf(newSongs)));
      return;
    }
    emit(
      HomeLoaded(
        newSongs: newSongs.getOrElse(() => const []),
        playlistSongs: playlistSongs.getOrElse(() => const []),
        featuredSong: featured.fold((_) => null, (song) => song),
      ),
    );
  }

  String _messageOf(Either<Failure, Object> result) =>
      result.fold((failure) => failure.message, (_) => '');

  @override
  void emit(HomeState state) {
    if (!isClosed) super.emit(state);
  }
}
