import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/auth/auth_controller.dart';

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

  Future<void> _submit() async {
    final auth = context.read<AuthController>();
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();

    if (u.isEmpty || p.isEmpty) {
      setState(() => _error = 'All fields required');
      return;
    }

    if (_signup) {
      final ok = await auth.signup(u, p);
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
      // ✅ NO NAVIGATION HERE
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Card(
          elevation: 10,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _signup ? 'Sign Up' : 'Login',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: _userCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration:
                        const InputDecoration(labelText: 'Password'),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],

                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _submit,
                    child: Text(_signup ? 'Create Account' : 'Login'),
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
    );
  }
}
