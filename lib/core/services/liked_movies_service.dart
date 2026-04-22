import 'package:shared_preferences/shared_preferences.dart';
import 'package:okshort/core/models/liked_movie_entry.dart';

const _kKey = 'liked_movies';

class LikedMoviesService {
  static Future<List<LikedMovieEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kKey);
    if (raw == null) return [];
    return LikedMovieEntry.listFromJsonString(raw);
  }

  static Future<void> save(LikedMovieEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await load();
    // Avoid duplicates
    final updated = [
      entry,
      ...list.where((e) => e.slug != entry.slug),
    ];
    await prefs.setString(_kKey, LikedMovieEntry.listToJsonString(updated));
  }

  static Future<void> remove(String slug) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await load();
    final updated = list.where((e) => e.slug != slug).toList();
    await prefs.setString(_kKey, LikedMovieEntry.listToJsonString(updated));
  }

  static Future<bool> isLiked(String slug) async {
    final list = await load();
    return list.any((e) => e.slug == slug);
  }
}
