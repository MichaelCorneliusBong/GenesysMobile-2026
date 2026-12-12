class UserModel {
  final String name;
  final String email;
  final bool isLoggedIn;
  final String? joinedLabel;
  final int bookmarksCount;
  final int quizPlayed;
  final int highestScore;
  final String? lastQuizResult;

  const UserModel({
    required this.name,
    required this.email,
    this.isLoggedIn = true,
    this.joinedLabel,
    this.bookmarksCount = 0,
    this.quizPlayed = 0,
    this.highestScore = 0,
    this.lastQuizResult,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'joinedLabel': joinedLabel,
      'bookmarksCount': bookmarksCount,
      'quizPlayed': quizPlayed,
      'highestScore': highestScore,
      'lastQuizResult': lastQuizResult,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: (json['name'] ?? 'Member').toString(),
      email: (json['email'] ?? '').toString(),
      joinedLabel: json['joinedLabel']?.toString(),
      bookmarksCount: (json['bookmarksCount'] as num?)?.toInt() ?? 0,
      quizPlayed: (json['quizPlayed'] as num?)?.toInt() ?? 0,
      highestScore: (json['highestScore'] as num?)?.toInt() ?? 0,
      lastQuizResult: json['lastQuizResult']?.toString(),
    );
  }
}
