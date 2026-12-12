import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'endpoints.dart';

class ApiService {
  ApiService._();

  static final GetStorage _box = GetStorage();

  static String get token => _box.read('token') ?? '';

  static void saveToken(String value) {
    _box.write('token', value);
  }

  static void clearToken() {
    _box.remove('token');
  }

  static Map<String, String> _headers({bool withAuth = false}) {
    final headers = {'Content-Type': 'application/json'};
    if (withAuth && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    throw Exception(data['message'] ?? 'Request failed');
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(Endpoints.login),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(Endpoints.register),
      headers: _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse(Endpoints.me),
      headers: _headers(withAuth: true),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getGenres() async {
    final response = await http.get(
      Uri.parse(Endpoints.genres),
      headers: _headers(),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getTrending() async {
    final response = await http.get(
      Uri.parse(Endpoints.trending),
      headers: _headers(),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getMovies({
    int page = 1,
    int limit = 10,
    int? genreId,
    String sort = 'popular',
  }) async {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
      'sort': sort,
    };
    if (genreId != null) {
      query['genre'] = '$genreId';
    }
    final uri = Uri.parse(Endpoints.movies).replace(queryParameters: query);
    final response = await http.get(uri, headers: _headers());
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> searchMovies({
    required String q,
    int page = 1,
  }) async {
    final uri = Uri.parse(Endpoints.search).replace(
      queryParameters: {'q': q, 'page': '$page'},
    );
    final response = await http.get(uri, headers: _headers());
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getMovieDetail(int id) async {
    final response = await http.get(
      Uri.parse(Endpoints.movieDetail(id)),
      headers: _headers(withAuth: true),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getMovieReviews(int id) async {
    final response = await http.get(
      Uri.parse(Endpoints.movieReviews(id)),
      headers: _headers(withAuth: true),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> addReview({
    required int movieId,
    required int rating,
    required String comment,
  }) async {
    final response = await http.post(
      Uri.parse(Endpoints.movieReviews(movieId)),
      headers: _headers(withAuth: true),
      body: jsonEncode({'rating': rating, 'comment': comment}),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getWatchlist() async {
    final response = await http.get(
      Uri.parse(Endpoints.watchlist),
      headers: _headers(withAuth: true),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> addToWatchlist(int movieId) async {
    final response = await http.post(
      Uri.parse(Endpoints.watchlist),
      headers: _headers(withAuth: true),
      body: jsonEncode({'movieId': movieId}),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> removeFromWatchlist(int movieId) async {
    final response = await http.delete(
      Uri.parse(Endpoints.removeWatchlist(movieId)),
      headers: _headers(withAuth: true),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse(Endpoints.profile),
      headers: _headers(withAuth: true),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> updateProfile(String name) async {
    final response = await http.put(
      Uri.parse(Endpoints.profile),
      headers: _headers(withAuth: true),
      body: jsonEncode({'name': name}),
    );
    return _handleResponse(response);
  }
}
