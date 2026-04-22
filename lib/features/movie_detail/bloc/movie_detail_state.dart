part of 'movie_detail_bloc.dart';

enum MovieDetailStatus { initial, loading, success, failure }

class MovieDetailState extends Equatable {
  final MovieDetailStatus status;
  final MovieDetail? movie;
  final List<Movie> recommendations;
  final int selectedEpisodeIndex;
  final String? error;

  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.movie,
    this.recommendations = const [],
    this.selectedEpisodeIndex = 0,
    this.error,
  });

  /// Episodes sorted ascending by episode number so tập 1 is always index 0.
  List<Episode> get episodes {
    final raw = movie?.episodes ?? [];
    if (raw.isEmpty) return raw;
    return List<Episode>.from(raw)
      ..sort((a, b) => _parseEpNumber(a.title).compareTo(_parseEpNumber(b.title)));
  }

  static int _parseEpNumber(String title) {
    final match = RegExp(r'\d+').firstMatch(title);
    // No number found (e.g. "Tập Cuối") → sort to the very end
    return match != null ? int.parse(match.group(0)!) : 999999;
  }

  Episode? get currentEpisode {
    if (episodes.isEmpty) return null;
    final idx = selectedEpisodeIndex.clamp(0, episodes.length - 1);
    return episodes[idx];
  }

  bool get isLoading => status == MovieDetailStatus.loading;

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MovieDetail? movie,
    List<Movie>? recommendations,
    int? selectedEpisodeIndex,
    String? error,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      movie: movie ?? this.movie,
      recommendations: recommendations ?? this.recommendations,
      selectedEpisodeIndex: selectedEpisodeIndex ?? this.selectedEpisodeIndex,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, movie, recommendations, selectedEpisodeIndex, error];
}
