class MovieModel {
  final int id;
  final String title;
  final String posterUrl;
  final String backdropUrl;
  final double rating;
  final int year;
  final String duration;
  final List<String> genres;
  final String storyline;
  final String director;
  final String tagline;
  final int voteCount;
  final List<String> cast;
  final bool isInWatchlist;

  MovieModel({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.backdropUrl,
    required this.rating,
    required this.year,
    required this.duration,
    required this.genres,
    this.storyline = '',
    this.director = '',
    this.tagline = '',
    this.voteCount = 0,
    this.cast = const [],
    this.isInWatchlist = false,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      posterUrl: (json['posterUrl'] ?? json['poster'] ?? '').toString(),
      backdropUrl: (json['backdropUrl'] ?? json['backdrop'] ?? '').toString(),
      rating: (json['rating'] ?? 0).toDouble(),
      year: int.tryParse('${json['year'] ?? 0}') ?? 0,
      duration: _formatDuration(json['duration'], json['runtime']),
      genres: (json['genres'] as List<dynamic>?)
              ?.map((e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
              .toList() ??
          [],
      storyline: (json['storyline'] ?? json['overview'] ?? '').toString(),
      director: json['director'] is Map
          ? (json['director']['name'] ?? '').toString()
          : (json['director'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      voteCount: int.tryParse('${json['voteCount'] ?? json['votes'] ?? 0}') ?? 0,
      cast: (json['cast'] as List<dynamic>?)
              ?.map((e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
              .toList() ??
          [],
      isInWatchlist: json['isInWatchlist'] ?? false,
    );
  }

  static String _formatDuration(dynamic duration, dynamic runtime) {
    if (duration != null && duration.toString().trim().isNotEmpty) {
      return duration.toString();
    }
    final mins = int.tryParse('${runtime ?? 0}') ?? 0;
    if (mins <= 0) return '';
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}
