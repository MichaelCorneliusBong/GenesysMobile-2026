import 'dart:async';

import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../data/quiz_repository.dart';
import '../models/quiz.dart';
import '../widgets/header_section.dart';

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
  String? _error;
  bool _loading = false;
  bool _submitting = false;
  bool _showMissing = false;

  Future<void> _startQuiz() async {
    if (_loading || _submitting) return;

    if (!_authRepo.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login dulu untuk mengikuti quiz.'),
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
          content: Text('Jawab dulu soal nomor $numbers.'),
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
        _questions = const [];
        _submitting = false;
      });
      unawaited(_authRepo.refreshProfile());
    } on QuizException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    }
  }

  void _reset() {
    setState(() {
      _questions = const [];
      _answers.clear();
      _result = null;
      _error = null;
      _showMissing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 20),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFE52E3D),
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'MENYIAPKAN SOAL QUIZ...',
                        style: TextStyle(
                          color: Color(0xFF757582),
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
      const Text(
        'Genesys Point Quiz',
        style: TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8),
      RichText(
        text: const TextSpan(
          style: TextStyle(
            color: Color(0xFF9E9EA8),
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
                color: Colors.white,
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
            backgroundColor: const Color(0xFFE52E3D),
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
          const Text(
            'Genesys Point Quiz',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$answered/${_questions.length}',
            style: const TextStyle(
              color: Color(0xFFE52E3D),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Text(
        'Pilih nilai Genesys Point yang benar untuk setiap kartu.',
        style: TextStyle(
          color: Color(0xFF9E9EA8),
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
            backgroundColor: const Color(0xFFE52E3D),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF5C1B23),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: _submitting
              ? const SizedBox(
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
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: missing ? const Color(0xFFE52E3D) : const Color(0xFF22222B),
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
                style: const TextStyle(
                  color: Color(0xFF8E8E9A),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              if (missing)
                const Text(
                  'BELUM DIJAWAB',
                  style: TextStyle(
                    color: Color(0xFFE52E3D),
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
          if (question.prompt.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              question.prompt,
              style: const TextStyle(
                color: Color(0xFF9E9EA8),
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
                        ? const Color(0xFF421016)
                        : const Color(0xFF1B1B24),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFE52E3D)
                          : const Color(0xFF2A2A35),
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
                              ? const Color(0xFFE52E3D)
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFE52E3D)
                                : const Color(0xFF757582),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        option.label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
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
    final perfect = result.score == result.total;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: perfect ? const Color(0xFF8B6B1D) : const Color(0xFF22222B),
        ),
      ),
      child: Column(
        children: [
          Icon(
            perfect ? Icons.workspace_premium : Icons.emoji_events_outlined,
            color: perfect ? const Color(0xFFE5B93D) : const Color(0xFFE52E3D),
            size: 52,
          ),
          const SizedBox(height: 14),
          Text(
            result.headline.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color:
                  perfect ? const Color(0xFFE5B93D) : const Color(0xFFE52E3D),
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'YOUR SCORE',
            style: TextStyle(
              color: Color(0xFF757582),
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
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: ' / ${result.total}',
                  style: const TextStyle(
                    color: Color(0xFF757582),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _startQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE52E3D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'PLAY AGAIN',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () {
                _reset();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF2A2A35)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text(
                'BACK TO QUIZ HOME',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF3A1A1E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.cloud_off_outlined,
                color: Color(0xFFE52E3D),
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'QUIZ TIDAK DAPAT DIMUAT',
                style: TextStyle(
                  color: Color(0xFFE52E3D),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _error ?? 'Terjadi kesalahan.',
            style: const TextStyle(
              color: Color(0xFF9E9EA8),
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
              label: const Text('Kembali'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF2A2A35)),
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
          color: const Color(0xFF421016),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF8B1D28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFE52E3D),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'QUIZ CHALLENGE',
              style: TextStyle(
                color: Color(0xFFE52E3D),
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
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF22222B)),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF22222B),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: const Color(0xFFE52E3D), size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF8E8E9A),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
