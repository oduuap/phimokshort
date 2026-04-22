import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/movie.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ApiClient _api;

  HomeBloc(this._api) : super(const HomeState()) {
    on<LoadMoviesEvent>(_onLoad);
    on<LoadMoreMoviesEvent>(_onLoadMore);
    on<FilterChangedEvent>(_onFilterChanged);
  }

  Future<void> _onLoad(LoadMoviesEvent event, Emitter<HomeState> emit) async {
    emit(
      state.copyWith(status: HomeStatus.loading, movies: [], currentPage: 1),
    );
    try {
      final res = await _api.getShortMovies(
        genre: state.genre,
        country: state.country,
        releaseYear: state.year,
        sortBy: state.sortBy,
        isAsc: state.isAsc,
        pageIndex: 1,
        pageSize: 12,
      );
      final data = res.data;
      if (data == null) throw Exception(res.message ?? 'Lỗi tải phim');
      emit(
        state.copyWith(
          status: HomeStatus.success,
          movies: data.items,
          currentPage: 1,
          totalPages: data.totalPages,
          hasMore: data.hasNextPage,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: HomeStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onLoadMore(
    LoadMoreMoviesEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(status: HomeStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final res = await _api.getShortMovies(
        genre: state.genre,
        country: state.country,
        releaseYear: state.year,
        sortBy: state.sortBy,
        isAsc: state.isAsc,
        pageIndex: nextPage,
        pageSize: 12,
      );
      final data = res.data;
      if (data == null) throw Exception(res.message);
      emit(
        state.copyWith(
          status: HomeStatus.success,
          movies: [...state.movies, ...data.items],
          currentPage: nextPage,
          totalPages: data.totalPages,
          hasMore: data.hasNextPage,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: HomeStatus.success),
      ); // restore success, no crash
    }
  }

  Future<void> _onFilterChanged(
    FilterChangedEvent event,
    Emitter<HomeState> emit,
  ) async {
    emit(
      state.copyWith(
        genre: event.genre,
        country: event.country,
        year: event.year,
        sortBy: event.sortBy,
        isAsc: event.isAsc,
      ),
    );
    add(const LoadMoviesEvent());
  }
}
