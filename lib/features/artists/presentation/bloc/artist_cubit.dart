import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/use_cases/get_album_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_artist_details_usecase.dart';

part 'artist_state.dart';

class ArtistCubit extends Cubit<ArtistState> {
  ArtistCubit({
    required GetArtistDetailsUsecase getArtistDetailsUsecase,
    required GetAlbumSongsUsecase getAlbumSongsUsecase,
  }) : _getArtistDetailsUsecase = getArtistDetailsUsecase,
       _getAlbumSongsUsecase = getAlbumSongsUsecase,
       super(const ArtistLoading());

  final GetArtistDetailsUsecase _getArtistDetailsUsecase;
  final GetAlbumSongsUsecase _getAlbumSongsUsecase;

  Future<void> load(int artistId) async {
    emit(const ArtistLoading());
    final result = await _getArtistDetailsUsecase(artistId);
    result.fold(
      (failure) => emit(ArtistError(failure.message)),
      (artist) => emit(ArtistLoaded(artist: artist)),
    );
  }

  /// Shows the songs of [albumId] in the Songs list; selecting the same
  /// album again goes back to the artist's top songs.
  Future<void> selectAlbum(int albumId) async {
    final current = state;
    if (current is! ArtistLoaded) return;
    if (current.selectedAlbumId == albumId) {
      emit(ArtistLoaded(artist: current.artist));
      return;
    }

    emit(
      ArtistLoaded(
        artist: current.artist,
        selectedAlbumId: albumId,
        isLoadingAlbum: true,
      ),
    );
    final result = await _getAlbumSongsUsecase(albumId);
    // Ignore a late answer if the user picked something else meanwhile.
    final latest = state;
    if (latest is! ArtistLoaded || latest.selectedAlbumId != albumId) return;

    result.fold(
      (failure) => emit(
        ArtistLoaded(artist: current.artist, errorMessage: failure.message),
      ),
      (songs) => emit(
        ArtistLoaded(
          artist: current.artist,
          selectedAlbumId: albumId,
          albumSongs: songs,
        ),
      ),
    );
  }

  @override
  void emit(ArtistState state) {
    if (!isClosed) super.emit(state);
  }
}
