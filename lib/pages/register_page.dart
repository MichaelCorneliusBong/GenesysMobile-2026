import 'package:flutter/material.dart';
import '../data/auth_repository.dart';
import '../widgets/custom_input_field.dart';
import 'otp_page.dart';
import '../widgets/header_section.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _captchaController = TextEditingController();

  final AuthRepository _authRepo = AuthRepository();

  bool _isSubmitting = false;
  bool _challengeLoading = true;
  String? _challengeError;
  String? _captchaQuestion;

  @override
  void initState() {
    super.initState();
    _loadChallenge();
  }

  Future<void> _loadChallenge() async {
    setState(() {
      _challengeLoading = true;
      _challengeError = null;
    });
    try {
      final challenge = await _authRepo.fetchRegisterChallenge();
      if (!mounted) return;
      setState(() {
        _captchaQuestion = challenge.question;
        _challengeLoading = false;
      });
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _captchaQuestion = null;
        _challengeError = error.message;
        _challengeLoading = false;
      });
    }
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
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_captchaQuestion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Security verification is not ready. Please retry.',
          ),
          backgroundColor: Color(0xFF1B1B24),
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final captchaAnswer = _captchaController.text.trim();

    setState(() => _isSubmitting = true);
    try {
      await _authRepo.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: _confirmPasswordController.text,
        captcha: captchaAnswer,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration Successful! Welcome, $name.'),
          backgroundColor: const Color(0xFF1B1B24),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    } on OtpRequiredException catch (error) {
      if (!mounted) return;
      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => OtpPage(email: error.email)),
      );
      if (!mounted) return;
      if (verified == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration Successful! Welcome, $name.'),
            backgroundColor: const Color(0xFF1B1B24),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      _captchaController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: const Color(0xFF1B1B24),
        ),
      );
      await _loadChallenge();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D11),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            const HeaderSection(),
            const SizedBox(height: 24),
            const Text(
              'CREATE ACCOUNT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Join the GenesysMeta community.',
              style: TextStyle(
                color: Color(0xFF9E9EA8),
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
                    hintText: 'e.g. KaibaDuels',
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
                    hintText: 'duelab@domain.com',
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
                    hintText: '••••••••',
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
                    hintText: '••••••••',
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
                      color: const Color(0xFF14141A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF22222B)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.check_box_outlined,
                                    color: Color(0xFFE52E3D), size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'SECURITY CHECK',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            _challengeLoading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFFFC107),
                                    ),
                                  )
                                : Text(
                                    'HUMAN VERIFICATION',
                                    style: TextStyle(
                                      color: const Color(0xFFFFC107)
                                          .withValues(alpha: 0.9),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_challengeError != null) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Color(0xFFE52E3D),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _challengeError!,
                                  style: const TextStyle(
                                    color: Color(0xFFF3A0A8),
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _loadChallenge,
                            icon: const Icon(Icons.refresh, size: 14),
                            label: const Text('Retry verification'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFE52E3D),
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
                                  color: const Color(0xFF1F1F28),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: _challengeLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFE52E3D),
                                        ),
                                      )
                                    : Text(
                                        _captchaQuestion ?? '—',
                                        style: const TextStyle(
                                          color: Colors.white,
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
                                  enabled: !_challengeLoading,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  validator: (val) {
                                    if (val == null || val.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Your answer',
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF5A5A66),
                                      fontSize: 13,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFF191921),
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF2B2B38),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE52E3D),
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
                      onPressed: _isSubmitting ? null : _submitRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE52E3D),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFF5C1B23),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: _isSubmitting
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
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: Color(0xFF8E8E9A),
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: const Text(
                          'LOGIN',
                          style: TextStyle(
                            color: Colors.white,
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
