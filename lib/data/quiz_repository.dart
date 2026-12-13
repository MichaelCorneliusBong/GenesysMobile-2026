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

    var page = await _postAnswers(token, answers);

    if (page.statusCode == 419 || page.statusCode == 403) {
      final freshToken = await _refreshToken();
      if (freshToken != null) {
        page = await _postAnswers(freshToken, answers);
      }
    }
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
    if (page.url.path == '/login') {
      throw const QuizException('Please log in to take the quiz.');
    }
    if (page.body.contains('Errors Occurred')) {
      throw QuizException(
        _extractErrors(page.body) ??
            'The quiz answers were rejected. Please try again.',
      );
    }

    final result = _parseResult(page.body);
    if (result == null) {
      return QuizResult(headline: _headline(page.body), score: -1, total: 0);
    }
    return result;
  }

  Future<WebSessionResponse> _postAnswers(
    String token,
    Map<String, String> answers,
  ) {
    return _session.postForm('/quiz/result', {
      '_token': token,
      ...answers,
    });
  }

  Future<String?> _refreshToken() async {
    try {
      final page = await _session.get('/quiz/play');
      return _extractToken(page.body);
    } catch (_) {
      return null;
    }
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
    final patterns = <RegExp>[
      RegExp(
        r'Your Score</div>\s*<div[^>]*>\s*(\d+)\s*<span[^>]*>\s*/\s*(\d+)',
        caseSensitive: false,
        dotAll: true,
      ),
      RegExp(
        r'data-score="(\d+)"[^>]*data-total="(\d+)"',
        caseSensitive: false,
        dotAll: true,
      ),
      RegExp(
        r'(?:score|your result)[^0-9]{0,200}?(\d+)\s*(?:<[^>]*>\s*)*/\s*(?:<[^>]*>\s*)*(\d+)',
        caseSensitive: false,
        dotAll: true,
      ),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(html);
      if (match == null) continue;
      final score = int.tryParse(match.group(1) ?? '');
      final total = int.tryParse(match.group(2) ?? '');
      if (score == null || total == null || total <= 0) continue;
      return QuizResult(
        headline: _headline(html),
        score: score,
        total: total,
      );
    }

    return null;
  }

  String _headline(String html) {
    final headline = stripHtml(_firstGroup(html, r'<h1[^>]*>(.*?)</h1>'))
        .replaceAll(RegExp(r'genesys\s*meta', caseSensitive: false), '')
        .replaceAll(RegExp(r'^[\s\-–—|:·]+'), '')
        .replaceAll(RegExp(r'[\s\-–—|:·]+$'), '')
        .trim();
    return headline.isEmpty ? 'Quiz Finished' : headline;
  }

  String? _extractErrors(String html) {
    final marker = RegExp(
      'Errors Occurred',
      caseSensitive: false,
    ).firstMatch(html);
    if (marker == null) return null;

    final rest = html.substring(marker.end);
    final heading = RegExp(
      'Quiz|Genesys Meta|Welcome Back',
      caseSensitive: false,
    ).firstMatch(rest);
    final end = heading?.start ?? (rest.length > 800 ? 800 : rest.length);
    final text = stripHtml(rest.substring(0, end))
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return text.isEmpty ? null : text;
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
