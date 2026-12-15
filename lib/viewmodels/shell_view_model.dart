import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShellViewModel extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;

  void goHome() => state = 0;
}

final shellViewModelProvider =
    NotifierProvider<ShellViewModel, int>(ShellViewModel.new);
