enum QuizType { meaningSeeker, speedReading, fillInTheBlank }

class QuizQuestion {
  final String id;
  final QuizType type;
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;
  final String? explanation;

  QuizQuestion({
    required this.id,
    required this.type,
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
    this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      type: QuizType.values.firstWhere((e) => e.toString() == "QuizType.\${json['type']}"),
      questionText: json['questionText'] as String,
      options: List<String>.from(json['options'] as List),
      correctOptionIndex: json['correctOptionIndex'] as int,
      explanation: json['explanation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'questionText': questionText,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
      'explanation': explanation,
    };
  }
}

class QuizProgress {
  final int totalPoints;
  final int currentStreak;
  final int maxStreak;
  final int gamesPlayed;

  QuizProgress({
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.maxStreak = 0,
    this.gamesPlayed = 0,
  });

  QuizProgress copyWith({
    int? totalPoints,
    int? currentStreak,
    int? maxStreak,
    int? gamesPlayed,
  }) {
    return QuizProgress(
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      maxStreak: maxStreak ?? this.maxStreak,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
    );
  }
}
