class Movie {
  final String id;
  final String title;
  final String? originalTitle;
  final String slug;
  final String? poster;
  final String? backdrop;
  final int? totalEpisodes;
  final int? currentEpisode;
  final bool isHot;
  final List<String>? genres;
  final List<String>? countries;
  final int? releaseYear;
  final int? duration;
  final int? viewCount;
  final double? rating;

  const Movie({
    required this.id,
    required this.title,
    this.originalTitle,
    required this.slug,
    this.poster,
    this.backdrop,
    this.totalEpisodes,
    this.currentEpisode,
    this.isHot = false,
    this.genres,
    this.countries,
    this.releaseYear,
    this.duration,
    this.viewCount,
    this.rating,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    double? ratingVal;
    final ratingObj = json['rating'];
    if (ratingObj is Map<String, dynamic>) {
      final avg = ratingObj['average'];
      if (avg is num) ratingVal = avg.toDouble();
    }

    return Movie(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      originalTitle: json['originalTitle'] as String?,
      slug: json['slug'] as String? ?? '',
      poster: json['poster'] as String?,
      backdrop: json['backdrop'] as String?,
      totalEpisodes: json['totalEpisodes'] as int?,
      currentEpisode: json['currentEpisode'] as int?,
      isHot: json['isHot'] as bool? ?? false,
      genres: (json['genres'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      countries: (json['countries'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      releaseYear: json['releaseYear'] as int?,
      duration: json['duration'] as int?,
      viewCount: json['viewCount'] as int?,
      rating: ratingVal,
    );
  }

  String get imageUrl => poster?.isNotEmpty == true ? poster! : (backdrop ?? '');

  String get episodeLabel {
    if (totalEpisodes != null && currentEpisode != null) {
      return '$currentEpisode/$totalEpisodes tập';
    }
    if (currentEpisode != null) return '$currentEpisode tập';
    return '';
  }
}

class VideoSource {
  final String? quality;
  final String? url;
  final String? embed;
  final bool? isDefault;
  final String? createdAt;

  const VideoSource({
    this.quality,
    this.url,
    this.embed,
    this.isDefault,
    this.createdAt,
  });

  factory VideoSource.fromJson(Map<String, dynamic> json) => VideoSource(
    quality: json['quality'] as String?,
    url: json['url'] as String?,
    embed: json['embed'] as String?,
    isDefault: json['isDefault'] as bool?,
    createdAt: json['createdAt'] as String?,
  );

  String? get playableUrl => url?.isNotEmpty == true ? url : null;
  String? get embedUrl => embed?.isNotEmpty == true ? embed : null;
}

class Episode {
  final String id;
  final String movieId;
  final String title;
  final List<VideoSource> videoSources;
  final String? server;
  final bool? isTrailer;
  final bool? isNew;

  const Episode({
    required this.id,
    required this.movieId,
    required this.title,
    required this.videoSources,
    this.server,
    this.isTrailer,
    this.isNew,
  });

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: json['id'] as String? ?? '',
    movieId: json['movieId'] as String? ?? '',
    title: json['title'] as String? ?? '',
    videoSources: (json['videoSources'] as List<dynamic>?)
            ?.map((e) => VideoSource.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    server: json['server'] as String?,
    isTrailer: json['isTrailer'] as bool?,
    isNew: json['isNew'] as bool?,
  );

  VideoSource? get defaultSource {
    if (videoSources.isEmpty) return null;
    return videoSources.firstWhere(
      (s) => s.isDefault == true,
      orElse: () => videoSources.first,
    );
  }
}

class MovieDetail extends Movie {
  final String? type;
  final String? status;
  final String? description;
  final List<String>? directors;
  final List<String>? actors;
  final List<Episode>? episodes;
  final bool? isFavourite;
  final bool? isLike;
  final String? trailer;

  const MovieDetail({
    required super.id,
    required super.title,
    super.originalTitle,
    required super.slug,
    super.poster,
    super.backdrop,
    super.totalEpisodes,
    super.currentEpisode,
    super.isHot,
    super.genres,
    super.countries,
    super.releaseYear,
    super.duration,
    super.viewCount,
    super.rating,
    this.type,
    this.status,
    this.description,
    this.directors,
    this.actors,
    this.episodes,
    this.isFavourite,
    this.isLike,
    this.trailer,
  });

  /// Description with all HTML tags stripped.
  String? get cleanDescription {
    if (description == null || description!.isEmpty) return null;
    return description!
        .replaceAll(RegExp(r'<[^>]*>'), '') // strip HTML tags
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .trim();
  }

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    double? ratingVal;
    final ratingObj = json['rating'];
    if (ratingObj is Map<String, dynamic>) {
      final avg = ratingObj['average'];
      if (avg is num) ratingVal = avg.toDouble();
    }

    return MovieDetail(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      originalTitle: json['originalTitle'] as String?,
      slug: json['slug'] as String? ?? '',
      poster: json['poster'] as String?,
      backdrop: json['backdrop'] as String?,
      totalEpisodes: json['totalEpisodes'] as int?,
      currentEpisode: json['currentEpisode'] as int?,
      isHot: json['isHot'] as bool? ?? false,
      genres: (json['genres'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      countries: (json['countries'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      releaseYear: json['releaseYear'] as int?,
      duration: json['duration'] as int?,
      viewCount: json['viewCount'] as int?,
      rating: ratingVal,
      type: json['type'] as String?,
      status: json['status'] as String?,
      description: json['description'] as String?,
      directors: (json['directors'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      actors: (json['actors'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      episodes: (json['episodes'] as List<dynamic>?)
          ?.map((e) => Episode.fromJson(e as Map<String, dynamic>))
          .toList(),
      isFavourite: json['isFavourite'] as bool?,
      isLike: json['isLike'] as bool?,
      trailer: json['trailer'] as String?,
    );
  }
}
