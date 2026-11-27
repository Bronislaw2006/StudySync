import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_background.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _signup = false;
  bool _obscurePassword = true;
  String? _error;
  UserRole _selectedRole = UserRole.student;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthController>();
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();

    if (u.isEmpty || p.isEmpty) {
      setState(() => _error = 'All fields required');
      return;
    }

    if (_signup) {
      final ok = await auth.signup(u, p, _selectedRole);
      if (!mounted) return;
      if (!ok) {
        setState(() => _error = 'User already exists');
        return;
      }

      setState(() {
        _signup = false;
        _error = 'Signup successful. Please login.';
      });
    } else {
      final ok = await auth.login(u, p);
      if (!mounted) return;
      if (!ok) {
        setState(() => _error = 'Invalid credentials');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    final palette = context.watch<ThemeController>().palette;
    final isSuccess = _error == 'Signup successful. Please login.';

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: Responsive.paddingAll(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.cardMaxWidth(context),
                ),
                child: Card(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          colors.card.withValues(alpha: 0.96),
                          colors.surface.withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: Responsive.paddingAll(context),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 74,
                            width: 74,
                            decoration: BoxDecoration(
                              gradient: palette.heroGradient,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: palette.primary.withValues(alpha: 0.24),
                                  blurRadius: 18,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _signup ? 'Create your account' : 'Welcome back',
                            style: TextStyle(
                              fontSize: Responsive.h1(context),
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _signup
                                ? 'Choose a role and start learning.'
                                : 'Sign in to continue your study flow.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _userCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Username',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passCtrl,
                            obscureText: _obscurePassword,
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                          ),
                          if (_signup) ...[
                            const SizedBox(height: 18),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Select Role',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              children: [
                                ChoiceChip(
                                  avatar: const Icon(
                                    Icons.cast_for_education_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Teacher'),
                                  selected: _selectedRole == UserRole.teacher,
                                  onSelected: (_) => setState(() {
                                    _selectedRole = UserRole.teacher;
                                  }),
                                ),
                                ChoiceChip(
                                  avatar: const Icon(
                                    Icons.auto_stories_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Student'),
                                  selected: _selectedRole == UserRole.student,
                                  onSelected: (_) => setState(() {
                                    _selectedRole = UserRole.student;
                                  }),
                                ),
                              ],
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: (isSuccess ? palette.success : palette.danger)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: (isSuccess ? palette.success : palette.danger)
                                      .withValues(alpha: 0.22),
                                ),
                              ),
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  color: isSuccess ? palette.success : palette.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _submit,
                              child: Text(_signup ? 'Create Account' : 'Login'),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _signup = !_signup;
                                _error = null;
                              });
                            },
                            child: Text(
                              _signup
                                  ? 'Already have an account? Login'
                                  : 'No account? Sign up',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
