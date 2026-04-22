part of 'movie_detail_bloc.dart';

abstract class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();
  @override
  List<Object?> get props => [];
}

class LoadMovieDetailEvent extends MovieDetailEvent {
  final String slug;
  final int initialEpisodeIndex;
  const LoadMovieDetailEvent(this.slug, {this.initialEpisodeIndex = 0});
  @override
  List<Object?> get props => [slug, initialEpisodeIndex];
}

class SelectEpisodeEvent extends MovieDetailEvent {
  final int index;
  const SelectEpisodeEvent(this.index);
  @override
  List<Object?> get props => [index];
}
