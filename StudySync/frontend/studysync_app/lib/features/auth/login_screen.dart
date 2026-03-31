import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_background.dart';
import '../../core/constants/responsive.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _signup = false;
  String? _error;
  UserRole _selectedRole = UserRole.student;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      _userCtrl.text = AuthController.adminUsername;
      _passCtrl.text = AuthController.adminPassword;
    }
  }

  Future<void> _loginAsAdmin() async {
    _userCtrl.text = AuthController.adminUsername;
    _passCtrl.text = AuthController.adminPassword;
    await _submit();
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
      if (!ok) {
        setState(() => _error = 'Invalid credentials');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: Responsive.paddingAll(context),
              child: Builder(
                builder: (context) => ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.cardMaxWidth(context)),
                  child: Card(
                    elevation: 8,
                    child: Padding(
                      padding: Responsive.paddingAll(context),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                            style: TextStyle(color: colors.textSecondary),
                          ),
                          if (!_signup) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Quick access',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Admin login: admin / admin123',
                                    style: TextStyle(color: colors.textSecondary),
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: OutlinedButton.icon(
                                      onPressed: _loginAsAdmin,
                                      icon: const Icon(Icons.admin_panel_settings),
                                      label: const Text('Continue as Admin'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),

                          TextField(
                            controller: _userCtrl,
                            decoration: const InputDecoration(labelText: 'Username'),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _passCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Password'),
                          ),

                          if (_signup) ...[
                            const SizedBox(height: 18),

                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Select Role",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),

                            const SizedBox(height: 10),

                            Wrap(
                              spacing: 10,
                              children: [
                                ChoiceChip(
                                  label: const Text('Teacher'),
                                  selected: _selectedRole == UserRole.teacher,
                                  onSelected: (_) => setState(() {
                                    _selectedRole = UserRole.teacher;
                                  }),
                                ),
                                ChoiceChip(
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
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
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
