import '../api/web_session.dart';
import '../models/quiz.dart';
import '../utils/text_utils.dart';

class QuizException implements Exception {
  final String message;

  const QuizException(this.message);

  @override
  String toString() => message;
}

class QuizRepository {
  final WebSession _session;

  String? _token;

  QuizRepository(this._session);

  Future<List<QuizQuestion>> loadQuiz() async {
    final page = await _session.get('/quiz/play');
    if (page.url.path != '/quiz/play') {
      throw const QuizException('Please log in to take the quiz.');
    }
    if (page.statusCode >= 500) {
      throw QuizException(
        'Server error (${page.statusCode}). Please try again later.',
      );
    }

    final questions = _parseQuestions(page.body);
    final token = _extractToken(page.body);
    if (questions.isEmpty || token == null) {
      throw const QuizException('Quiz questions could not be loaded. Please try again.');
    }

    _token = token;
    return questions;
  }

  Future<QuizResult> submitQuiz(Map<String, String> answers) async {
    final token = _token;
    if (token == null) {
      throw const QuizException('Quiz has not started. Reload questions.');
    }

    final page = await _session.postForm('/quiz/result', {
      '_token': token,
      ...answers,
    });
    _token = null;

    if (page.statusCode == 419) {
      throw const QuizException(
        'Quiz session expired. Start a new quiz to continue.',
      );
    }
    if (page.statusCode >= 500) {
      throw QuizException(
        'Server error (${page.statusCode}). Please try again later.',
      );
    }

    final result = _parseResult(page.body);
    if (result == null) {
      throw const QuizException('Quiz result could not be read. Please try again.');
    }
    return result;
  }

  List<QuizQuestion> _parseQuestions(String html) {
    final marker = RegExp(r'data-question="(\d+)"');
    final matches = marker.allMatches(html).toList();
    final questions = <QuizQuestion>[];

    for (var index = 0; index < matches.length; index++) {
      final start = matches[index].start;
      final end =
          index + 1 < matches.length ? matches[index + 1].start : html.length;
      final block = html.substring(start, end);
      final number = int.tryParse(matches[index].group(1) ?? '') ?? index + 1;

      final optionPattern = RegExp(
        r'<input[^>]*name="(answer_\d+)"[^>]*value="([^"]*)"[^>]*>\s*'
        r'<div[^>]*>\s*(.*?)\s*</div>',
        caseSensitive: false,
        dotAll: true,
      );
      final options = <QuizOption>[];
      for (final match in optionPattern.allMatches(block)) {
        final value = decodeEntities(match.group(2) ?? '').trim();
        final label = stripHtml(match.group(3)).trim();
        options.add(
          QuizOption(
            field: match.group(1) ?? '',
            value: value,
            label: label.isEmpty ? value : label,
          ),
        );
      }
      if (options.isEmpty) continue;

      final cardName = stripHtml(
        _firstGroup(block, r'<h2[^>]*>(.*?)</h2>'),
      );
      final prompt = stripHtml(
        _firstGroup(block, r'<p[^>]*>(.*?)</p>'),
      );

      questions.add(
        QuizQuestion(
          number: number,
          cardName: cardName.isEmpty ? 'Question $number' : cardName,
          prompt: prompt,
          field: options.first.field,
          options: options,
        ),
      );
    }

    return questions;
  }

  QuizResult? _parseResult(String html) {
    final scoreMatch = RegExp(
      r'Your Score</div>\s*<div[^>]*>\s*(\d+)\s*<span[^>]*>\s*/\s*(\d+)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(html);
    if (scoreMatch == null) return null;

    final score = int.tryParse(scoreMatch.group(1) ?? '');
    final total = int.tryParse(scoreMatch.group(2) ?? '');
    if (score == null || total == null) return null;

    final headline = stripHtml(
      _firstGroup(html, r'<h1[^>]*>(.*?)</h1>'),
    );

    return QuizResult(
      headline: headline.isEmpty ? 'Quiz Finished' : headline,
      score: score,
      total: total,
    );
  }

  String? _extractToken(String html) {
    return _firstGroup(html, r'name="_token"\s+value="([^"]+)"');
  }

  String _firstGroup(String input, String pattern) {
    final match = RegExp(
      pattern,
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(input);
    return match?.group(1)?.trim() ?? '';
  }
}
