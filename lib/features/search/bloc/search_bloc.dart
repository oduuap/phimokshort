import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/movie.dart';

part 'search_event.dart';
part 'search_state.dart';

const _kDebounceMs = 500;

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final ApiClient _api;
  Timer? _debounce;

  SearchBloc(this._api) : super(const SearchState()) {
    on<SearchQueryChangedEvent>(_onQueryChanged);
    on<ClearSearchEvent>(_onClear);
    on<_DoSearchEvent>(_onSearch);
  }

  void _onQueryChanged(
    SearchQueryChangedEvent event,
    Emitter<SearchState> emit,
  ) {
    _debounce?.cancel();

    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }

    emit(state.copyWith(status: SearchStatus.loading, query: query));

    _debounce = Timer(const Duration(milliseconds: _kDebounceMs), () {
      add(_DoSearchEvent(query));
    });
  }

  Future<void> _onSearch(
    _DoSearchEvent event,
    Emitter<SearchState> emit,
  ) async {
    // Guard: if query changed since debounce fired, skip stale result
    if (event.query != state.query) return;
    try {
      final res = await _api.searchMovies(keyword: event.query);
      final results = res.data?.items ?? [];
      emit(state.copyWith(status: SearchStatus.success, results: results));
    } catch (e) {
      emit(state.copyWith(status: SearchStatus.failure, error: e.toString()));
    }
  }

  void _onClear(ClearSearchEvent event, Emitter<SearchState> emit) {
    _debounce?.cancel();
    emit(const SearchState());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}

// Internal event triggered after debounce
class _DoSearchEvent extends SearchEvent {
  final String query;
  const _DoSearchEvent(this.query);
  @override
  List<Object?> get props => [query];
}
