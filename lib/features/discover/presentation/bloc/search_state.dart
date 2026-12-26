part of 'search_cubit.dart';

sealed class SearchState {
  const SearchState();
}

final class SearchIdle extends SearchState {
  const SearchIdle();
}

final class SearchLoading extends SearchState {
  const SearchLoading(this.term);

  final String term;
}

final class SearchLoaded extends SearchState {
  const SearchLoaded({required this.term, required this.songs});

  final String term;
  final List<SongEntity> songs;
}

final class SearchError extends SearchState {
  const SearchError({required this.term, required this.message});

  final String term;
  final String message;
}
