class ApiPaths {
  ApiPaths._();

  static const String movies = '/api/Movies';
  static const String searchSuggestions = '/api/movies/search/suggestions';

  static String movieDetail(String slug) => '/api/movies/$slug';
  static String recommendations(String slug) => '/api/Movies/$slug/recommendations';

  // Auth
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String logout = '/api/auth/logout';
  static const String refreshToken = '/api/auth/refresh-token';

  // Like
  static String likeMovie(String slug) => '/api/Movies/$slug/like';
  static String dislikeMovie(String slug) => '/api/Movies/$slug/dislike';
}
