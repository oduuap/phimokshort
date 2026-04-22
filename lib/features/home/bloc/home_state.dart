part of 'home_bloc.dart';

enum HomeStatus { initial, loading, success, failure, loadingMore }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<Movie> movies;
  final int currentPage;
  final int totalPages;
  final bool hasMore;
  final String? error;
  final String? genre;
  final String? country;
  final int? year;
  final int sortBy;
  final bool isAsc;

  const HomeState({
    this.status = HomeStatus.initial,
    this.movies = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasMore = false,
    this.error,
    this.genre,
    this.country,
    this.year,
    this.sortBy = 0,
    this.isAsc = false,
  });

  bool get isLoading => status == HomeStatus.loading;
  bool get isLoadingMore => status == HomeStatus.loadingMore;

  HomeState copyWith({
    HomeStatus? status,
    List<Movie>? movies,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? error,
    String? genre,
    String? country,
    int? year,
    int? sortBy,
    bool? isAsc,
  }) {
    return HomeState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      error: error ?? this.error,
      genre: genre ?? this.genre,
      country: country ?? this.country,
      year: year ?? this.year,
      sortBy: sortBy ?? this.sortBy,
      isAsc: isAsc ?? this.isAsc,
    );
  }

  @override
  List<Object?> get props => [
    status, movies, currentPage, totalPages, hasMore,
    error, genre, country, year, sortBy, isAsc,
  ];
}
