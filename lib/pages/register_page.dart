import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/custom_input_field.dart';
import 'otp_page.dart';
import '../widgets/header_section.dart';
import '../theme/app_theme.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _captchaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(authViewModelProvider.notifier).loadRegisterChallenge();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    if (ref.read(authViewModelProvider).isBusy) return;
    if (!_formKey.currentState!.validate()) return;

    final viewModel = ref.read(authViewModelProvider.notifier);
    if (ref.read(authViewModelProvider).challengeQuestion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Security verification is not ready. Please retry.',
          ),
          backgroundColor: context.colors.surfaceAlt,
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final captchaAnswer = _captchaController.text.trim();

    final outcome = await viewModel.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: _confirmPasswordController.text,
        captcha: captchaAnswer,
      );
      if (!mounted) return;

    if (!mounted) return;

    if (outcome == RegisterOutcome.failed) {
      _captchaController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(authViewModelProvider).error ??
                'Registration failed. Please try again.',
          ),
          backgroundColor: context.colors.surfaceAlt,
        ),
      );
      await viewModel.loadRegisterChallenge();
      return;
    }

    if (outcome == RegisterOutcome.otpRequired) {
      final otpEmail = ref.read(authViewModelProvider).otpEmail;
      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => OtpPage(email: otpEmail ?? '')),
      );
      if (!mounted || verified != true) return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Registration Successful! Welcome, $name.'),
        backgroundColor: context.colors.surfaceAlt,
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authViewModelProvider);
    final isBusy = auth.isBusy;
    final challengeLoading = auth.challengeLoading;
    final challengeError = auth.challengeError;
    final captchaQuestion = auth.challengeQuestion;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 24),
            Text(
              'CREATE ACCOUNT',
              style: TextStyle(
                color: context.colors.text,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Join the GenesysMeta community.',
              style: TextStyle(
                color: context.colors.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomInputField(
                    label: 'Name',
                    hintText: 'Name',
                    prefixIcon: Icons.badge_outlined,
                    controller: _nameController,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Name cannot be empty';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomInputField(
                    label: 'Email',
                    hintText: 'Email',
                    prefixIcon: Icons.email_outlined,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Email cannot be empty';
                      }
                      if (!val.contains('@')) {
                        return 'Invalid email format';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomInputField(
                    label: 'Password',
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outlined,
                    isPassword: true,
                    controller: _passwordController,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Password cannot be empty';
                      }
                      if (val.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomInputField(
                    label: 'Confirm Password',
                    hintText: 'Confirm Password',
                    prefixIcon: Icons.lock_outlined,
                    isPassword: true,
                    controller: _confirmPasswordController,
                    validator: (val) {
                      if (val != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.check_box_outlined,
                                    color: context.colors.accent, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'SECURITY CHECK',
                                  style: TextStyle(
                                    color: context.colors.text,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            challengeLoading
                                ? SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: context.colors.gold,
                                    ),
                                  )
                                : Text(
                                    'HUMAN VERIFICATION',
                                    style: TextStyle(
                                      color: context.colors.gold
                                          .withValues(alpha: 0.9),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (challengeError != null) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: context.colors.accent,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  challengeError,
                                  style: TextStyle(
                                    color: context.colors.accentSoft,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => ref
                                .read(authViewModelProvider.notifier)
                                .loadRegisterChallenge(),
                            icon: const Icon(Icons.refresh, size: 14),
                            label: const Text('Retry verification'),
                            style: TextButton.styleFrom(
                              foregroundColor: context.colors.accent,
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ] else
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.chip,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: challengeLoading
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: context.colors.accent,
                                        ),
                                      )
                                    : Text(
                                        captchaQuestion ?? '—',
                                        style: TextStyle(
                                          color: context.colors.text,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _captchaController,
                                  keyboardType: TextInputType.number,
                                  enabled: !challengeLoading,
                                  style: TextStyle(
                                    color: context.colors.text,
                                    fontSize: 14,
                                  ),
                                  validator: (val) {
                                    if (val == null || val.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Answer',
                                    hintStyle: TextStyle(
                                      color: context.colors.textFaint,
                                      fontSize: 13,
                                    ),
                                    filled: true,
                                    fillColor: context.colors.surfaceAlt,
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: BorderSide(
                                        color: context.colors.borderStrong,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: BorderSide(
                                        color: context.colors.accent,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isBusy ? null : _submitRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.accent,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: context.colors.accentDeep,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: isBusy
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
                                Text(
                                  'REGISTER',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: context.colors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: Text(
                          'LOGIN',
                          style: TextStyle(
                            color: context.colors.text,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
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
    );
  }
}
