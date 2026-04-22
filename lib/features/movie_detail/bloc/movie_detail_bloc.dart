import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/movie.dart';

part 'movie_detail_event.dart';
part 'movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  final ApiClient _api;

  MovieDetailBloc(this._api) : super(const MovieDetailState()) {
    on<LoadMovieDetailEvent>(_onLoad);
    on<SelectEpisodeEvent>(_onSelectEpisode);
  }

  Future<void> _onLoad(
    LoadMovieDetailEvent event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(state.copyWith(status: MovieDetailStatus.loading));
    try {
      final res = await _api.getMovieDetail(event.slug);
      if (res.data == null) {
        throw Exception(res.message ?? 'Không tải được phim');
      }

      final recommendations = await _api.getRecommendations(event.slug);

      emit(
        state.copyWith(
          status: MovieDetailStatus.success,
          movie: res.data,
          recommendations: recommendations,
          selectedEpisodeIndex: event.initialEpisodeIndex,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: MovieDetailStatus.failure, error: e.toString()),
      );
    }
  }

  void _onSelectEpisode(
    SelectEpisodeEvent event,
    Emitter<MovieDetailState> emit,
  ) {
    emit(state.copyWith(selectedEpisodeIndex: event.index));
  }
}
