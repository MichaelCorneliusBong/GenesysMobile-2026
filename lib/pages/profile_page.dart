import 'dart:async';

import 'package:flutter/material.dart';
import '../data/auth_repository.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/header_section.dart';
import '../widgets/section_title.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthRepository _authRepo = AuthRepository();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  late String _lastUserName;
  late String _lastUserEmail;
  bool _isSaving = false;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    final user = _authRepo.currentUser;
    _lastUserName = user?.name ?? '';
    _lastUserEmail = user?.email ?? '';
    _nameController = TextEditingController(text: _lastUserName);
    _emailController = TextEditingController(text: _lastUserEmail);
    _authRepo.addListener(_onAuthChanged);
    unawaited(_authRepo.refreshProfile());
  }

  @override
  void dispose() {
    _authRepo.removeListener(_onAuthChanged);
    _nameController.dispose();
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    final user = _authRepo.currentUser;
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
    setState(() {});
  }

  Future<void> _saveChanges() async {
    if (_isSaving || _isLoggingOut) return;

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

    setState(() => _isSaving = true);
    try {
      await _authRepo.updateProfile(
        name: name,
        password: password.isEmpty ? null : password,
        confirmPassword:
            password.isEmpty ? null : _confirmPasswordController.text,
      );
      if (!mounted) return;
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      _showSnack('Account changes successfully saved!');
    } on AuthException catch (error) {
      if (!mounted) return;
      _showSnack(error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleLogout() async {
    if (_isSaving || _isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    await _authRepo.logout();
    if (!mounted) return;
    _showSnack('Successfully Logged Out.');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1B1B24),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authRepo.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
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
                color: const Color(0xFF14141A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF22222B)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22222B),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Color(0xFF6E6E7A),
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
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '—',
                          style: const TextStyle(
                            color: Color(0xFF8E8E9A),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE52E3D),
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
                                color: const Color(0xFF421016),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'MEMBER',
                                style: TextStyle(
                                  color: Color(0xFFE52E3D),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              (user?.joinedLabel ?? '—').toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF6E6E7A),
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
                    valueColor: const Color(0xFFE52E3D),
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
            const SectionTitle(title: 'ACCOUNT SETTINGS'),
            const SizedBox(height: 16),
            CustomInputField(
              label: 'Name',
              hintText: 'Your name',
              prefixIcon: Icons.person_outline,
              controller: _nameController,
            ),
            const SizedBox(height: 14),
            CustomInputField(
              label: 'Email',
              hintText: 'Account email',
              prefixIcon: Icons.email_outlined,
              controller: _emailController,
              readOnly: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),
            CustomInputField(
              label: 'New Password',
              hintText: 'Leave blank to keep current',
              prefixIcon: Icons.lock_outlined,
              isPassword: true,
              controller: _newPasswordController,
            ),
            const SizedBox(height: 14),
            CustomInputField(
              label: 'Confirm Password',
              hintText: '••••••••',
              prefixIcon: Icons.lock_outlined,
              isPassword: true,
              controller: _confirmPasswordController,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: (_isSaving || _isLoggingOut) ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE52E3D),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF5C1B23),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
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
                    (_isSaving || _isLoggingOut) ? null : _handleLogout,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF191921),
                  foregroundColor: const Color(0xFFE52E3D),
                  side: const BorderSide(color: Color(0xFF2B2B38)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: _isLoggingOut
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFE52E3D),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout,
                              size: 18, color: Color(0xFFE52E3D)),
                          SizedBox(width: 8),
                          Text(
                            'LOG OUT',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE52E3D),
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

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color valueColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF22222B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF8E8E9A),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(icon, color: const Color(0xFF5A5A66), size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
