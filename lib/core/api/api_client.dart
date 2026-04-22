import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:okshort/core/models/auth/login_body.dart';
import 'package:okshort/core/models/auth/login_response.dart';
import 'package:okshort/core/models/auth/signup_body.dart';
import 'package:okshort/core/models/base_response.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/services/auth_storage_service.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'api_paths.dart';

// Marks a request as already retried after refresh to prevent infinite loops.
const _kRetryAfterRefresh = 'retryAfterRefresh';

class ApiClient {
  late final Dio _dio;

  // Fires when the refresh-token call fails — subscriber should force logout.
  final _unauthorizedController = StreamController<void>.broadcast();
  Stream<void> get onUnauthorized => _unauthorizedController.stream;

  // Single-flight guard: only one refresh in-flight at a time.
  Completer<String?>? _refreshCompleter;

  ApiClient() {
    final baseUrl = dotenv.env['API_URL'] ?? 'https://api-client.phimhayok.net';

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
        ),
      );
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (!_shouldHandleUnauthorized(
            error.requestOptions,
            error.response?.statusCode,
            error.response?.data,
          )) {
            return handler.next(error);
          }

          final newToken = await _refreshAccessTokenSingleFlight();
          if (newToken == null || newToken.isEmpty) {
            _emitUnauthorized();
            return handler.reject(error);
          }

          try {
            final retried = await _retryWithToken(error.requestOptions, newToken);
            return handler.resolve(retried);
          } catch (e) {
            return handler.reject(error);
          }
        },
      ),
    );
  }

  // ── Auth header ──────────────────────────────────────────────────────────────

  void setAuthToken(String? token) {
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  void dispose() {
    _unauthorizedController.close();
  }

  // ── Token refresh internals ──────────────────────────────────────────────────

  bool _shouldHandleUnauthorized(
    RequestOptions options,
    int? httpStatus,
    dynamic body,
  ) {
    // Already retried once → stop.
    if (options.extra[_kRetryAfterRefresh] == true) return false;

    // Never refresh on auth endpoints themselves.
    final path = options.path.toLowerCase();
    if (path.contains('/api/auth/login') ||
        path.contains('/api/auth/register') ||
        path.contains('/api/auth/refresh-token')) {
      return false;
    }

    // HTTP 401 or body statusCode 401.
    final bodyStatus =
        body is Map ? body['statusCode'] as int? : null;
    return httpStatus == HttpStatus.unauthorized ||
        bodyStatus == HttpStatus.unauthorized;
  }

  Future<String?> _refreshAccessTokenSingleFlight() async {
    // If another refresh is already in-flight, wait for it.
    final existing = _refreshCompleter;
    if (existing != null) return existing.future;

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final accessToken = await AuthStorageService.getAccessToken();
      final refreshToken = await AuthStorageService.getRefreshToken();

      if (accessToken == null || refreshToken == null) {
        completer.complete(null);
        return null;
      }

      // Use a separate Dio instance so the interceptor doesn't intercept this.
      final refreshDio = Dio(BaseOptions(
        baseUrl: _dio.options.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ));

      final response = await refreshDio.post(
        ApiPaths.refreshToken,
        data: {'accessToken': accessToken, 'refreshToken': refreshToken},
      );

      final data = response.data as Map<String, dynamic>;
      final isOk = data['isOk'] as bool? ?? false;
      final statusCode = data['statusCode'] as int? ?? 0;

      if (!isOk || statusCode != 200) {
        completer.complete(null);
        return null;
      }

      final loginData = LoginData.fromJson(
        data['data'] as Map<String, dynamic>,
      );

      await AuthStorageService.saveTokens(
        accessToken: loginData.accessToken,
        refreshToken: loginData.refreshToken,
      );
      setAuthToken(loginData.accessToken);

      completer.complete(loginData.accessToken);
      return loginData.accessToken;
    } catch (e) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<Response<dynamic>> _retryWithToken(
    RequestOptions options,
    String token,
  ) {
    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_kRetryAfterRefresh] = true;
    return _dio.fetch<dynamic>(options);
  }

  void _emitUnauthorized() {
    if (!_unauthorizedController.isClosed) {
      _unauthorizedController.add(null);
    }
  }

  // ── Auth ─────────────────────────────────────────────────────────────────────

  Future<BaseResponse<LoginData>> login(LoginBody body) async {
    final response = await _dio.post(
      ApiPaths.login,
      data: body.toJson(),
    );
    return BaseResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => LoginData.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<BaseResponse<dynamic>> register(SignupBody body) async {
    final response = await _dio.post(
      ApiPaths.register,
      data: body.toJson(),
    );
    return BaseResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => data,
    );
  }

  Future<void> logout(String token) async {
    try {
      await _dio.post(
        ApiPaths.logout,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {
      // Best effort
    }
  }

  // ── Like ─────────────────────────────────────────────────────────────────────

  Future<bool> likeMovie(String slug) async {
    try {
      final response = await _dio.post(ApiPaths.likeMovie(slug));
      final json = response.data as Map<String, dynamic>;
      final status = json['statusCode'] as int? ?? json['status'] as int? ?? 0;
      return status == 200 || status == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlikeMovie(String slug) async {
    try {
      final response = await _dio.delete(ApiPaths.likeMovie(slug));
      final json = response.data as Map<String, dynamic>;
      final status = json['statusCode'] as int? ?? json['status'] as int? ?? 0;
      return status == 200 || status == 204;
    } catch (_) {
      return false;
    }
  }

  // ── Movies ───────────────────────────────────────────────────────────────────

  /// Lấy danh sách phim ngắn (type=4) với phân trang và filter
  Future<BaseResponse<PaginatedData<Movie>>> getShortMovies({
    String? search,
    String? genre,
    String? country,
    int? releaseYear,
    int pageIndex = 1,
    int pageSize = 12,
    int sortBy = 0,
    bool isAsc = false,
  }) async {
    final response = await _dio.get(
      ApiPaths.movies,
      queryParameters: {
        'type': 4, // short movie
        if (search != null && search.isNotEmpty) 'search': search,
        // ignore: use_null_aware_elements
        if (genre != null) 'genre': genre,
        // ignore: use_null_aware_elements
        if (country != null) 'country': country,
        // ignore: use_null_aware_elements
        if (releaseYear != null) 'releaseYear': releaseYear,
        'pageIndex': pageIndex,
        'pageSize': pageSize,
        'sort.sortBy': sortBy,
        'sort.isAsc': isAsc,
      },
    );

    return BaseResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) =>
          PaginatedData.fromJson(data as Map<String, dynamic>, Movie.fromJson),
    );
  }

  /// Lấy chi tiết phim
  Future<BaseResponse<MovieDetail>> getMovieDetail(String slug) async {
    final response = await _dio.get(ApiPaths.movieDetail(slug));
    return BaseResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) => MovieDetail.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Tìm kiếm phim ngắn
  Future<BaseResponse<PaginatedData<Movie>>> searchMovies({
    required String keyword,
    int pageIndex = 1,
    int pageSize = 12,
  }) async {
    final response = await _dio.get(
      ApiPaths.movies,
      queryParameters: {
        'type': 4,
        'search': keyword,
        'pageIndex': pageIndex,
        'pageSize': pageSize,
      },
    );

    return BaseResponse.fromJson(
      response.data as Map<String, dynamic>,
      (data) =>
          PaginatedData.fromJson(data as Map<String, dynamic>, Movie.fromJson),
    );
  }

  /// Gợi ý phim liên quan
  Future<List<Movie>> getRecommendations(String slug) async {
    try {
      final response = await _dio.get(
        ApiPaths.recommendations(slug),
        queryParameters: {'limit': 10},
      );
      final json = response.data as Map<String, dynamic>;
      final raw = json['data'] as List<dynamic>? ?? [];
      return raw.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }
}
