part of 'search_bloc.dart';

enum SearchStatus { idle, loading, success, failure }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<Movie> results;
  final String? error;

  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.error,
  });

  bool get isLoading => status == SearchStatus.loading;
  bool get isEmpty => status == SearchStatus.success && results.isEmpty;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<Movie>? results,
    String? error,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, query, results, error];
}
