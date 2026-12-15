import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/shell_view_model.dart';
import '../viewmodels/theme_view_model.dart';
import '../viewmodels/update_view_model.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/update_dialog.dart';
import '../widgets/header_section.dart';
import '../widgets/section_title.dart';
import '../theme/app_theme.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  late String _lastUserName;
  late String _lastUserEmail;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authViewModelProvider).user;
    _lastUserName = user?.name ?? '';
    _lastUserEmail = user?.email ?? '';
    _nameController = TextEditingController(text: _lastUserName);
    _emailController = TextEditingController(text: _lastUserEmail);
    unawaited(ref.read(authViewModelProvider.notifier).refreshProfile());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _syncControllers(UserModel? user) {
    final name = user?.name ?? '';
    final email = user?.email ?? '';
    if (_nameController.text == _lastUserName) {
      _nameController.text = name;
    }
    if (_emailController.text == _lastUserEmail) {
      _emailController.text = email;
    }
    _lastUserName = name;
    _lastUserEmail = email;
  }

  Future<void> _saveChanges() async {
    final auth = ref.read(authViewModelProvider);
    if (auth.isSavingProfile || auth.isLoggingOut) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Name cannot be empty.');
      return;
    }

    final password = _newPasswordController.text;
    if (password.isNotEmpty && password.length < 6) {
      _showSnack('Password must be at least 6 characters.');
      return;
    }
    if (password != _confirmPasswordController.text) {
      _showSnack('Passwords do not match.');
      return;
    }

    final error = await ref
        .read(authViewModelProvider.notifier)
        .updateProfile(
          name: name,
          password: password.isEmpty ? null : password,
          confirmPassword:
              password.isEmpty ? null : _confirmPasswordController.text,
        );
    if (!mounted) return;
    if (error != null) {
      _showSnack(error);
      return;
    }
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    _showSnack('Account changes successfully saved!');
  }

  Future<void> _handleLogout() async {
    final auth = ref.read(authViewModelProvider);
    if (auth.isSavingProfile || auth.isLoggingOut) return;
    await ref.read(authViewModelProvider.notifier).logout();
    if (!mounted) return;
    _showSnack('Successfully Logged Out.');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _checkForUpdates() async {
    final viewModel = ref.read(updateViewModelProvider);
    if (viewModel.isChecking) return;
    final outcome =
        await ref.read(updateViewModelProvider.notifier).check();
    if (!mounted) return;
    if (outcome == UpdateCheckOutcome.updateAvailable) {
      final info = ref.read(updateViewModelProvider).availableUpdate;
      if (info != null) {
        await showAppUpdateDialog(
          context,
          info,
          onLater: () =>
              ref.read(updateViewModelProvider.notifier).dismissUpdate(),
        );
      }
      return;
    }
    if (outcome == UpdateCheckOutcome.upToDate) {
      _showSnack('You are using the latest version.');
      return;
    }
    _showSnack(
      ref.read(updateViewModelProvider).error ??
          'Unable to check for updates.',
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.colors.surfaceAlt,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authViewModelProvider, (_, next) {
      _syncControllers(next.user);
    });
    final user = ref.watch(
      authViewModelProvider.select((viewModel) => viewModel.user),
    );
    final isSaving = ref.watch(
      authViewModelProvider.select((viewModel) => viewModel.isSavingProfile),
    );
    final isLoggingOut = ref.watch(
      authViewModelProvider.select((viewModel) => viewModel.isLoggingOut),
    );
    final isCheckingUpdate = ref.watch(
      updateViewModelProvider.select((viewModel) => viewModel.isChecking),
    );

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.colors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: context.colors.border,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.person,
                      color: context.colors.textFaint,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (user?.name ?? 'GUEST').toUpperCase(),
                          style: TextStyle(
                            color: context.colors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '—',
                          style: TextStyle(
                            color: context.colors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: context.colors.accent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check,
                                  color: Colors.white, size: 10),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: context.colors.accentSurface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'MEMBER',
                                style: TextStyle(
                                  color: context.colors.accent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              (user?.joinedLabel ?? '—').toUpperCase(),
                              style: TextStyle(
                                color: context.colors.textFaint,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'BOOKMARKS',
                    value: '${user?.bookmarksCount ?? 0}',
                    icon: Icons.bookmark_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'QUIZ PLAYED',
                    value: '${user?.quizPlayed ?? 0}',
                    icon: Icons.person_outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'HIGHEST SCORE',
                    value: '${user?.highestScore ?? 0}',
                    icon: Icons.military_tech_outlined,
                    valueColor: context.colors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'LAST QUIZ RESULT',
                    value: user?.lastQuizResult ?? '-',
                    icon: Icons.history,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const SectionTitle(title: 'QUICK ACTIONS'),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.colors.border),
              ),
              child: Column(
                children: [
                  _buildActionTile(
                    icon: Icons.bookmark_outline,
                    label: 'My Bookmarks',
                    onTap: () {
                      Navigator.of(context)
                          .popUntil((route) => route.isFirst);
                      ref.read(shellViewModelProvider.notifier).select(5);
                    },
                  ),
                  Divider(
                    height: 1,
                    color: context.colors.border,
                  ),
                  _buildActionTile(
                    icon: Icons.quiz_outlined,
                    label: 'Quiz Mode',
                    onTap: () {
                      Navigator.of(context)
                          .popUntil((route) => route.isFirst);
                      ref.read(shellViewModelProvider.notifier).select(6);
                    },
                  ),
                  Divider(
                    height: 1,
                    color: context.colors.border,
                  ),
                  Builder(
                    builder: (context) {
                      final isDark = ref.watch(
                        themeViewModelProvider.select(
                          (viewModel) => viewModel.isDark,
                        ),
                      );
                      final themeViewModel =
                          ref.read(themeViewModelProvider.notifier);
                      return _buildActionTile(
                        icon: isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        label: isDark ? 'Dark Mode' : 'Light Mode',
                        trailing: Switch(
                          value: isDark,
                          activeThumbColor: context.colors.accent,
                          onChanged: (_) => themeViewModel.toggle(),
                        ),
                        onTap: themeViewModel.toggle,
                      );
                    },
                  ),
                  Divider(
                    height: 1,
                    color: context.colors.border,
                  ),
                  _buildActionTile(
                    icon: Icons.system_update_outlined,
                    label: isCheckingUpdate
                        ? 'Checking for Updates...'
                        : 'Check for Updates',
                    trailing: isCheckingUpdate
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.colors.accent,
                            ),
                          )
                        : null,
                    onTap: _checkForUpdates,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const SectionTitle(title: 'ACCOUNT SETTINGS'),
            const SizedBox(height: 16),
            CustomInputField(
              label: 'Name',
              hintText: 'Name',
              prefixIcon: Icons.person_outline,
              controller: _nameController,
            ),
            const SizedBox(height: 14),
            CustomInputField(
              label: 'Email',
              hintText: 'Email',
              prefixIcon: Icons.email_outlined,
              controller: _emailController,
              readOnly: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),
            CustomInputField(
              label: 'New Password',
              hintText: 'New Password',
              prefixIcon: Icons.lock_outlined,
              isPassword: true,
              controller: _newPasswordController,
            ),
            const SizedBox(height: 14),
            CustomInputField(
              label: 'Confirm Password',
              hintText: 'Confirm Password',
              prefixIcon: Icons.lock_outlined,
              isPassword: true,
              controller: _confirmPasswordController,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: (isSaving || isLoggingOut) ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: context.colors.accentDeep,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: isSaving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save_outlined, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'SAVE CHANGES',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed:
                    (isSaving || isLoggingOut) ? null : _handleLogout,
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.surfaceAlt,
                  foregroundColor: context.colors.accent,
                  side: BorderSide(color: context.colors.borderStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: isLoggingOut
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.colors.accent,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout,
                              size: 18, color: context.colors.accent),
                          SizedBox(width: 8),
                          Text(
                            'LOG OUT',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: context.colors.accent,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: context.colors.textSoft, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: context.colors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: context.colors.textFaint,
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    final resolvedValueColor = valueColor ?? context.colors.text;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(icon, color: context.colors.textFaint, size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: resolvedValueColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
