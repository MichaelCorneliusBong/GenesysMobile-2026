import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ViewModel for the bottom navigation state of the app shell.
class ShellViewModel extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;

  void goHome() => state = 0;
}

final shellViewModelProvider =
    NotifierProvider<ShellViewModel, int>(ShellViewModel.new);
