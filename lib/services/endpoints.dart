class Endpoints {
  Endpoints._();

  static const String baseUrl = 'https://cinebox-exam-api.onrender.com/api';
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String me = '$baseUrl/auth/me';
  static const String genres = '$baseUrl/genres';
  static const String trending = '$baseUrl/movies/trending';
  static const String movies = '$baseUrl/movies';
  static const String search = '$baseUrl/movies/search';
  static const String watchlist = '$baseUrl/watchlist';
  static const String profile = '$baseUrl/profile';

  static String movieDetail(int id) => '$baseUrl/movies/$id';
  static String movieReviews(int id) => '$baseUrl/movies/$id/reviews';
  static String removeWatchlist(int movieId) => '$baseUrl/watchlist/$movieId';
}
