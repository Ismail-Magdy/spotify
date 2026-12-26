import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/use_cases/search_songs_usecase.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._searchSongsUsecase, {
    this.debounce = const Duration(milliseconds: 450),
  }) : super(const SearchIdle());

  final SearchSongsUsecase _searchSongsUsecase;
  final Duration debounce;

  Timer? _debounceTimer;
  int _requestId = 0;

  /// Call on every keystroke: waits for typing to pause before searching.
  void onQueryChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      _requestId++; // drop any search still in flight
      emit(const SearchIdle());
      return;
    }
    _debounceTimer = Timer(debounce, () => search(query));
  }

  /// Searches right away (e.g. the keyboard's search button, or Retry).
  Future<void> search(String query) async {
    _debounceTimer?.cancel();
    final term = query.trim();
    if (term.isEmpty) {
      emit(const SearchIdle());
      return;
    }

    final requestId = ++_requestId;
    emit(SearchLoading(term));
    final result = await _searchSongsUsecase(term);
    if (requestId != _requestId) return; // a newer search took over

    result.fold(
      (failure) => emit(SearchError(term: term, message: failure.message)),
      (songs) => emit(SearchLoaded(term: term, songs: songs)),
    );
  }

  @override
  void emit(SearchState state) {
    if (!isClosed) super.emit(state);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
