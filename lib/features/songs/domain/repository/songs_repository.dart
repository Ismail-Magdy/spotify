import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

abstract class SongsRepository {
  /// Songs in the same order as [ids]; unknown or unplayable ids are skipped.
  Future<Either<Failure, List<SongEntity>>> getSongsByIds(List<String> ids);

  Future<Either<Failure, List<SongEntity>>> searchSongs(String term);

  Future<Either<Failure, ArtistDetailsEntity>> getArtistDetails(int artistId);

  Future<Either<Failure, List<SongEntity>>> getAlbumSongs(int albumId);
}
