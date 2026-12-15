import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/update_repository.dart';

final updateRepositoryProvider = Provider<UpdateRepository>((ref) {
  final repository = UpdateRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

enum UpdateCheckOutcome { updateAvailable, upToDate, failed }

class UpdateViewModel extends ChangeNotifier {
  UpdateViewModel(
    this._repository, {
    Future<String> Function()? currentVersionLoader,
  }) : _loadCurrentVersion = currentVersionLoader ?? _readInstalledVersion;

  final UpdateRepository _repository;
  final Future<String> Function() _loadCurrentVersion;

  AppUpdateInfo? _availableUpdate;
  bool _isChecking = false;
  String? _error;
  String? _currentVersion;

  AppUpdateInfo? get availableUpdate => _availableUpdate;
  bool get isChecking => _isChecking;
  String? get error => _error;
  String? get currentVersion => _currentVersion;

  Future<UpdateCheckOutcome> check({bool silent = false}) async {
    if (_isChecking) return UpdateCheckOutcome.upToDate;
    _isChecking = true;
    if (!silent) _error = null;
    notifyListeners();

    try {
      final current = _currentVersion ?? await _loadCurrentVersion();
      _currentVersion = current;
      final latest = await _repository.fetchLatestRelease();
      if (latest == null || !isNewerVersion(latest.latestVersion, current)) {
        _availableUpdate = null;
        return UpdateCheckOutcome.upToDate;
      }
      _availableUpdate = latest;
      return UpdateCheckOutcome.updateAvailable;
    } on UpdateCheckException catch (exception) {
      _error = exception.message;
      return UpdateCheckOutcome.failed;
    } catch (_) {
      _error = 'Unable to check for updates. Please try again later.';
      return UpdateCheckOutcome.failed;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }

  void dismissUpdate() {
    if (_availableUpdate == null) return;
    _availableUpdate = null;
    notifyListeners();
  }

  static Future<String> _readInstalledVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }
}

final updateViewModelProvider =
    ChangeNotifierProvider<UpdateViewModel>((ref) {
  return UpdateViewModel(ref.watch(updateRepositoryProvider));
});
