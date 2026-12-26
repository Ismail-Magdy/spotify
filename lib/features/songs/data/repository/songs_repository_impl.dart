import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/songs/data/data_source/songs_remote_data_source.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';

class SongsRepositoryImpl implements SongsRepository {
  final SongsRemoteDataSource remoteDataSource;

  SongsRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<SongEntity>>> getSongsByIds(List<String> ids) {
    return _guard(() => remoteDataSource.getSongsByIds(ids));
  }

  @override
  Future<Either<Failure, List<SongEntity>>> searchSongs(String term) {
    return _guard(() => remoteDataSource.searchSongs(term));
  }

  @override
  Future<Either<Failure, ArtistDetailsEntity>> getArtistDetails(int artistId) {
    return _guard(() => remoteDataSource.getArtistDetails(artistId));
  }

  @override
  Future<Either<Failure, List<SongEntity>>> getAlbumSongs(int albumId) {
    return _guard(() => remoteDataSource.getAlbumSongs(albumId));
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on SocketException {
      return const Left(OfflineFailure(AppStrings.noInternetConnection));
    } on TimeoutException {
      return const Left(OfflineFailure(AppStrings.noInternetConnection));
    } on http.ClientException {
      return const Left(OfflineFailure(AppStrings.noInternetConnection));
    } catch (e) {
      log('Catalog request failed', error: e, name: 'SongsRepository');
      return const Left(ServerFailure(AppStrings.couldNotLoadSongs));
    }
  }
}
