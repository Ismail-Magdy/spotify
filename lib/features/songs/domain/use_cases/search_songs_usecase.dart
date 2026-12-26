import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';

class SearchSongsUsecase {
  final SongsRepository songsRepository;
  SearchSongsUsecase(this.songsRepository);

  /// A blank term returns no songs without calling the server.
  Future<Either<Failure, List<SongEntity>>> call(String term) async {
    final query = term.trim();
    if (query.isEmpty) return const Right([]);
    return songsRepository.searchSongs(query);
  }
}
