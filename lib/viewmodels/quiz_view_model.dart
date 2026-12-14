import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/quiz_repository.dart';
import '../models/quiz.dart';
import 'auth_view_model.dart';

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository(ref.watch(authRepositoryProvider).session);
});

class QuizViewState {
  final List<QuizQuestion> questions;
  final Map<String, String> answers;
  final QuizResult? result;
  final String? resultNote;
  final String? error;
  final bool loading;
  final bool submitting;
  final bool showMissing;

  const QuizViewState({
    this.questions = const [],
    this.answers = const {},
    this.result,
    this.resultNote,
    this.error,
    this.loading = false,
    this.submitting = false,
    this.showMissing = false,
  });

  int get answeredCount => answers.length;

  QuizViewState copyWith({
    List<QuizQuestion>? questions,
    Map<String, String>? answers,
    QuizResult? result,
    String? resultNote,
    String? error,
    bool? loading,
    bool? submitting,
    bool? showMissing,
    bool clearResult = false,
    bool clearError = false,
  }) {
    return QuizViewState(
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      result: clearResult ? null : (result ?? this.result),
      resultNote: clearResult ? null : (resultNote ?? this.resultNote),
      error: clearError ? null : (error ?? this.error),
      loading: loading ?? this.loading,
      submitting: submitting ?? this.submitting,
      showMissing: showMissing ?? this.showMissing,
    );
  }
}

/// ViewModel for the quiz flow: start, answer, submit and reset.
class QuizViewModel extends Notifier<QuizViewState> {
  @override
  QuizViewState build() => const QuizViewState();

  bool get isLoggedIn => ref.read(authViewModelProvider).isLoggedIn;

  /// Returns false when the user must log in first.
  Future<bool> startQuiz() async {
    if (state.loading || state.submitting) return true;
    if (!isLoggedIn) return false;

    state = state.copyWith(
      loading: true,
      clearError: true,
      clearResult: true,
      questions: const [],
      answers: const {},
      showMissing: false,
    );

    try {
      final questions = await ref.read(quizRepositoryProvider).loadQuiz();
      state = state.copyWith(questions: questions, loading: false);
      return true;
    } on QuizException catch (exception) {
      state = state.copyWith(error: exception.message, loading: false);
      return true;
    }
  }

  void answer(String field, String value) {
    state = state.copyWith(answers: {...state.answers, field: value});
  }

  /// Returns the unanswered questions. An empty list means submit succeeded.
  Future<List<QuizQuestion>> submit() async {
    if (state.submitting) return const [];

    final missing = state.questions
        .where((question) => state.answers[question.field] == null)
        .toList();
    if (missing.isNotEmpty) {
      state = state.copyWith(showMissing: true);
      return missing;
    }

    state = state.copyWith(submitting: true);
    try {
      final result = await ref
          .read(quizRepositoryProvider)
          .submitQuiz(Map.of(state.answers));
      state = QuizViewState(
        answers: state.answers,
        result: result,
        questions: const [],
      );
      unawaited(ref.read(authViewModelProvider).refreshProfile());
      return const [];
    } on QuizException catch (exception) {
      state = QuizViewState(
        result: const QuizResult(
          headline: 'Quiz Finished',
          score: -1,
          total: 0,
        ),
        resultNote: exception.message,
      );
      return const [];
    }
  }

  void reset() {
    state = const QuizViewState();
  }

  void dismissError() {
    state = state.copyWith(clearError: true);
  }
}

final quizViewModelProvider =
    NotifierProvider<QuizViewModel, QuizViewState>(QuizViewModel.new);
