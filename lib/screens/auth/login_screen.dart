import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await _auth.login(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      setState(() => _error = _friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(String e) {
    if (e.contains('user-not-found')) return 'No account with that email.';
    if (e.contains('wrong-password')) return 'Wrong password.';
    if (e.contains('invalid-email')) return 'Invalid email address.';
    if (e.contains('too-many-requests')) return 'Too many attempts. Try later.';
    if (e.contains('invalid-credential')) return 'Invalid email or password.';
    return 'Login failed. Check your connection.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [WingColors.darkBg, WingColors.darkSurface],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // App icon/title
                    const Icon(Icons.local_fire_department,
                        color: WingColors.wingOrange, size: 64),
                    const SizedBox(height: 12),
                    Text('Wings Near Me',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: WingColors.wingOrange,
                              fontWeight: FontWeight.bold,
                            )),
                    const SizedBox(height: 8),
                    Text('Sign in to track your wings',
                        style: TextStyle(color: WingColors.textSecondary)),
                    const SizedBox(height: 40),

                    // Email
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) =>
                          v == null || !v.contains('@') ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) =>
                          v == null || v.length < 6 ? '6+ characters' : null,
                    ),
                    const SizedBox(height: 24),

                    // Error
                    if (_error != null) ...[
                      Text(_error!, style: const TextStyle(color: WingColors.wingRed)),
                      const SizedBox(height: 12),
                    ],

                    // Login button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        child: _loading
                            ? const SizedBox(
                                height: 20, width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Sign In'),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Register link
                    TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/register'),
                      child: const Text("Don't have an account? Create one"),
                    ),

                    const SizedBox(height: 24),

                    // Browse without account
                    OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/home'),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Just browse the feed'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: WingColors.textSecondary,
                        side: BorderSide(color: WingColors.textSecondary.withValues(alpha: 0.3)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
