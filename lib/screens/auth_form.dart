import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:todo_app/theme/app_theme.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({super.key});
  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController(), _email = TextEditingController();
  final _password = TextEditingController(), _confirm = TextEditingController();
  bool _login = true, _busy = false, _showPassword = false;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _password.dispose(); _confirm.dispose(); super.dispose();
  }

  String _authError(FirebaseAuthException e) => switch (e.code) {
    'invalid-email' => 'That email address does not look valid.',
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
    'email-already-in-use' => 'An account already exists for this email.',
    'weak-password' => 'Choose a stronger password (at least 7 characters).',
    'network-request-failed' => 'Check your internet connection and try again.',
    'too-many-requests' => 'Too many attempts. Please wait a moment and retry.',
    _ => e.message ?? 'Authentication failed. Please try again.',
  };

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (_login) {
        await auth.signInWithEmailAndPassword(email: _email.text.trim(), password: _password.text);
      } else {
        final result = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(), password: _password.text);
        await FirebaseFirestore.instance.collection('users').doc(result.user!.uid).set({
          'username': _name.text.trim(), 'email': _email.text.trim(),
        });
        await result.user?.updateDisplayName(_name.text.trim());
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_authError(e))));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Please try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email address first.')));
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset link sent. Check your inbox.')));
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_authError(e))));
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(22), child: Form(
      key: _key, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            _tab('Login', true), _tab('Sign Up', false),
          ])),
        const SizedBox(height: 22),
        AnimatedSwitcher(duration: const Duration(milliseconds: 260), child: Column(
          key: ValueKey(_login), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!_login) ...[
            TextFormField(controller: _name, textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => !_login && (v == null || v.trim().length < 2) ? 'Enter your name.' : null),
            const SizedBox(height: 13),
          ],
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline)),
            validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? 'Enter a valid email.' : null),
          const SizedBox(height: 13),
          TextFormField(controller: _password, obscureText: !_showPassword,
            decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility))),
            validator: (v) => v == null || v.length < 7 ? 'Use at least 7 characters.' : null),
          if (!_login) ...[
            const SizedBox(height: 13),
            TextFormField(controller: _confirm, obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm password', prefixIcon: Icon(Icons.lock_reset)),
              validator: (v) => v != _password.text ? 'Passwords do not match.' : null),
          ],
        ])),
        if (_login) Align(alignment: Alignment.centerRight,
          child: TextButton(onPressed: _busy ? null : _forgotPassword, child: const Text('Forgot password?'))),
        const SizedBox(height: 8),
        ElevatedButton(onPressed: _busy ? null : _submit,
          child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(_login ? 'Login' : 'Create account')),
        const SizedBox(height: 10),
        TextButton(onPressed: _busy ? null : () => setState(() {
          _login = !_login; _key.currentState?.reset();
        }), child: Text(_login ? 'New here? Create an account' : 'Already have an account? Login')),
      ]),
    )),
  );

  Widget _tab(String text, bool loginTab) {
    final selected = _login == loginTab;
    return Expanded(child: GestureDetector(
      onTap: () { if (!selected && !_busy) setState(() => _login = loginTab); },
      child: AnimatedContainer(duration: const Duration(milliseconds: 220), padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: selected ? AppTheme.violet : Colors.transparent, borderRadius: BorderRadius.circular(13)),
        child: Text(text, textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color)),
      ),
    ));
  }
}
