import 'dart:async';

import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/quiz_repository.dart';
import '../models/quiz.dart';
import '../widgets/header_section.dart';
import '../theme/app_theme.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final AuthRepository _authRepo = AuthRepository();
  late final QuizRepository _quizRepo = QuizRepository(_authRepo.session);

  List<QuizQuestion> _questions = const [];
  final Map<String, String> _answers = {};
  QuizResult? _result;
  String? _resultNote;
  String? _error;
  bool _loading = false;
  bool _submitting = false;
  bool _showMissing = false;

  Future<void> _startQuiz() async {
    if (_loading || _submitting) return;

    if (!_authRepo.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to take the quiz.'),
          duration: Duration(seconds: 2),
        ),
      );
      await Navigator.pushNamed(context, '/login');
      if (!mounted || !_authRepo.isLoggedIn) return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = null;
      _resultNote = null;
      _answers.clear();
      _showMissing = false;
    });

    try {
      final questions = await _quizRepo.loadQuiz();
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } on QuizException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final missing = _questions
        .where((question) => _answers[question.field] == null)
        .toList();
    if (missing.isNotEmpty) {
      setState(() => _showMissing = true);
      final numbers = missing.map((question) => question.number).join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please answer question number $numbers first.'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await _quizRepo.submitQuiz(Map.of(_answers));
      if (!mounted) return;
      setState(() {
        _result = result;
        _resultNote = null;
        _questions = const [];
        _submitting = false;
      });
      unawaited(_authRepo.refreshProfile());
    } on QuizException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _result = const QuizResult(
          headline: 'Quiz Finished',
          score: -1,
          total: 0,
        );
        _resultNote = error.message;
        _questions = const [];
      });
    }
  }

  void _reset() {
    setState(() {
      _questions = const [];
      _answers.clear();
      _result = null;
      _resultNote = null;
      _error = null;
      _showMissing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 20),
            if (_loading)
              Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.colors.accent,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'PREPARING QUIZ QUESTIONS...',
                        style: TextStyle(
                          color: context.colors.textMuted,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (_error != null)
              _buildError()
            else if (_result != null)
              _buildResult(_result!)
            else if (_questions.isNotEmpty)
              ..._buildQuestions()
            else
              ..._buildIntro(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildIntro() {
    return [
      _buildBadge(),
      const SizedBox(height: 12),
      Text(
        'Genesys Point Quiz',
        style: TextStyle(
          color: context.colors.text,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8),
      RichText(
        text: TextSpan(
          style: TextStyle(
            color: context.colors.textMuted,
            fontSize: 13,
            height: 1.45,
          ),
          children: [
            TextSpan(
              text:
                  'Test your knowledge of the Genesys Format. You will answer ',
            ),
            TextSpan(
              text: '10 questions',
              style: TextStyle(
                color: context.colors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: ' about the Genesys Point value of popular cards.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      _buildOptionCard(
        icon: Icons.check_box_outlined,
        title: '10 Questions',
        subtitle: 'Standard tier',
      ),
      const SizedBox(height: 12),
      _buildOptionCard(
        icon: Icons.timer_outlined,
        title: 'No Time Limit',
        subtitle: 'Deliberate pace',
      ),
      const SizedBox(height: 12),
      _buildOptionCard(
        icon: Icons.star_outline,
        title: 'Challenge Mode',
        subtitle: 'Ranked rating',
      ),
      const SizedBox(height: 28),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: _startQuiz,
          style: ElevatedButton.styleFrom(
            backgroundColor: context.colors.accent,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'START QUIZ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.arrow_forward, size: 18),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
    ];
  }

  List<Widget> _buildQuestions() {
    final answered = _answers.length;
    return [
      _buildBadge(),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Genesys Point Quiz',
            style: TextStyle(
              color: context.colors.text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$answered/${_questions.length}',
            style: TextStyle(
              color: context.colors.accent,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        'Select the correct Genesys Point value for each card.',
        style: TextStyle(
          color: context.colors.textMuted,
          fontSize: 12,
          height: 1.4,
        ),
      ),
      const SizedBox(height: 18),
      ..._questions.map(_buildQuestionCard),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: context.colors.accent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: context.colors.accentDeep,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: _submitting
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'SUBMIT ANSWERS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
      const SizedBox(height: 20),
    ];
  }

  Widget _buildQuestionCard(QuizQuestion question) {
    final selected = _answers[question.field];
    final missing = _showMissing && selected == null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: missing ? context.colors.accent : context.colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${question.number}',
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              if (missing)
                Text(
                  'NOT ANSWERED YET',
                  style: TextStyle(
                    color: context.colors.accent,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            question.cardName,
            style: TextStyle(
              color: context.colors.text,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
          if (question.prompt.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              question.prompt,
              style: TextStyle(
                color: context.colors.textMuted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          ...question.options.map((option) {
            final isSelected = selected == option.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () {
                  setState(() {
                    _answers[question.field] = option.value;
                  });
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.accentSurface
                        : context.colors.surfaceAlt,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? context.colors.accent
                          : context.colors.borderStrong,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? context.colors.accent
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? context.colors.accent
                                : context.colors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        option.label,
                        style: TextStyle(
                          color: isSelected
                              ? context.colors.accentOnSurface
                              : context.colors.textMuted,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResult(QuizResult result) {
    final hasScore = result.score >= 0 && result.total > 0;
    final perfect = hasScore && result.score == result.total;
    final accent = context.colors.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.12),
              border: Border.all(color: accent, width: 2),
            ),
            child: Icon(
              perfect ? Icons.workspace_premium : Icons.emoji_events,
              color: accent,
              size: 38,
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
              children: [
                TextSpan(
                  text: 'GENESYS',
                  style: TextStyle(color: context.colors.text),
                ),
                TextSpan(
                  text: 'META',
                  style: TextStyle(color: accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            result.headline.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.text,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            perfect
                ? 'Flawless run. Every answer is correct.'
                : 'Your answers have been submitted.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          if (hasScore) ...[
            Text(
              'YOUR SCORE',
              style: TextStyle(
                color: context.colors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${result.score}',
                    style: TextStyle(
                      color: context.colors.text,
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextSpan(
                    text: ' / ${result.total}',
                    style: TextStyle(
                      color: context.colors.textMuted,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ] else
            Text(
              'The score is not shown here. Open your profile to see the latest quiz result.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textMuted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          if (_resultNote != null) ...[
            const SizedBox(height: 14),
            Text(
              _resultNote!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textFaint,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _openProfile,
              icon: const Icon(Icons.person_outline, size: 18),
              label: const Text(
                'VIEW MY PROFILE',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _startQuiz,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text(
                'PLAY AGAIN',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.text,
                side: BorderSide(color: context.colors.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          TextButton(
            onPressed: _reset,
            style: TextButton.styleFrom(
              foregroundColor: context.colors.textMuted,
            ),
            child: const Text(
              'BACK TO QUIZ HOME',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openProfile() {
    Navigator.pushNamed(context, '/profile');
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colors.dangerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.cloud_off_outlined,
                color: context.colors.accent,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'UNABLE TO LOAD QUIZ',
                style: TextStyle(
                  color: context.colors.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _error ?? 'An error occurred.',
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _error = null;
                  _result = null;
                });
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.text,
                side: BorderSide(color: context.colors.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: context.colors.accentSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.accentBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'QUIZ CHALLENGE',
              style: TextStyle(
                color: context.colors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.colors.border,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: context.colors.accent, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: context.colors.text,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
