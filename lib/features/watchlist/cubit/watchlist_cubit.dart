import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/models/liked_movie_entry.dart';
import 'package:okshort/core/services/liked_movies_service.dart';

class WatchlistCubit extends Cubit<List<LikedMovieEntry>> {
  WatchlistCubit() : super(const []);

  Future<void> load() async {
    final list = await LikedMoviesService.load();
    emit(list);
  }

  bool isLiked(String slug) => state.any((e) => e.slug == slug);

  Future<void> addMovie(LikedMovieEntry entry) async {
    await LikedMoviesService.save(entry);
    emit([entry, ...state.where((e) => e.slug != entry.slug)]);
  }

  Future<void> removeMovie(String slug) async {
    await LikedMoviesService.remove(slug);
    emit(state.where((e) => e.slug != slug).toList());
  }
}
