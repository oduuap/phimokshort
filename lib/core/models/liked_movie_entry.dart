import 'dart:convert';

class LikedMovieEntry {
  final String slug;
  final String title;
  final String imageUrl;
  final String episodeLabel;
  final bool isHot;

  const LikedMovieEntry({
    required this.slug,
    required this.title,
    required this.imageUrl,
    required this.episodeLabel,
    this.isHot = false,
  });

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'title': title,
        'imageUrl': imageUrl,
        'episodeLabel': episodeLabel,
        'isHot': isHot,
      };

  factory LikedMovieEntry.fromJson(Map<String, dynamic> j) => LikedMovieEntry(
        slug: j['slug'] as String? ?? '',
        title: j['title'] as String? ?? '',
        imageUrl: j['imageUrl'] as String? ?? '',
        episodeLabel: j['episodeLabel'] as String? ?? '',
        isHot: j['isHot'] as bool? ?? false,
      );

  static List<LikedMovieEntry> listFromJsonString(String raw) {
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => LikedMovieEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String listToJsonString(List<LikedMovieEntry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());
}
