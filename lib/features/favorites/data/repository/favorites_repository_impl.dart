import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/favorites/data/data_source/favorites_local_data_source.dart';
import 'package:spotify/features/favorites/domain/repository/favorites_repository.dart';
import 'package:spotify/features/songs/data/models/song_model.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource localDataSource;

  FavoritesRepositoryImpl(this.localDataSource);

  @override
  Either<Failure, List<SongEntity>> getFavorites() {
    try {
      return Right(localDataSource.getFavorites());
    } catch (e) {
      log('Could not read favorites', error: e, name: 'FavoritesRepository');
      return const Left(CacheFailure(AppStrings.couldNotSaveFavorites));
    }
  }

  @override
  Future<Either<Failure, void>> saveFavorites(List<SongEntity> songs) async {
    try {
      await localDataSource.saveFavorites(
        songs.map(SongModel.fromEntity).toList(),
      );
      return const Right(null);
    } catch (e) {
      log('Could not save favorites', error: e, name: 'FavoritesRepository');
      return const Left(CacheFailure(AppStrings.couldNotSaveFavorites));
    }
  }
}
