part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class LoadMoviesEvent extends HomeEvent {
  final bool refresh;
  const LoadMoviesEvent({this.refresh = false});
  @override
  List<Object?> get props => [refresh];
}

class LoadMoreMoviesEvent extends HomeEvent {
  const LoadMoreMoviesEvent();
}

class FilterChangedEvent extends HomeEvent {
  final String? genre;
  final String? country;
  final int? year;
  final int sortBy;
  final bool isAsc;

  const FilterChangedEvent({
    this.genre,
    this.country,
    this.year,
    this.sortBy = 0,
    this.isAsc = false,
  });

  @override
  List<Object?> get props => [genre, country, year, sortBy, isAsc];
}
