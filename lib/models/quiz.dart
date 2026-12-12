class QuizOption {
  final String field;
  final String value;
  final String label;

  const QuizOption({
    required this.field,
    required this.value,
    required this.label,
  });
}

class QuizQuestion {
  final int number;
  final String cardName;
  final String prompt;
  final String field;
  final List<QuizOption> options;

  const QuizQuestion({
    required this.number,
    required this.cardName,
    required this.prompt,
    required this.field,
    required this.options,
  });
}

class QuizResult {
  final String headline;
  final int score;
  final int total;

  const QuizResult({
    required this.headline,
    required this.score,
    required this.total,
  });
}
