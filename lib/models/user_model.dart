class UserModel {
  final int id;
  final String name;
  final String email;
  final int watchlistCount;
  final int reviewCount;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.watchlistCount = 0,
    this.reviewCount = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      watchlistCount: json['watchlistCount'] ?? 0,
      reviewCount: json['reviewCount'] ?? 0,
    );
  }
}
