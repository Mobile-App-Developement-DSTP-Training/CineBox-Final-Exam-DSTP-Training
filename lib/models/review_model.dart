class ReviewModel {
  final int id;
  final String userName;
  final int rating;
  final String comment;
  final String createdAt;
  final bool isMine;

  ReviewModel({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt = '',
    this.isMine = false,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    return ReviewModel(
      id: json['id'] ?? 0,
      userName: user is Map ? (user['name'] ?? 'User') : (json['userName'] ?? 'User'),
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
      createdAt: json['createdAt'] ?? '',
      isMine: json['isMine'] ?? false,
    );
  }
}
