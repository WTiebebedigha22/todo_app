import 'package:flutter/material.dart';
import 'package:todo_app/screens/auth_form.dart';
import 'package:todo_app/theme/app_theme.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: dark ? const [Color(0xFF211936), AppTheme.darkBg] :
            const [Color(0xFFEDE6FF), AppTheme.lightBg, Color(0xFFF8F7FC)],
        )),
        child: SafeArea(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            children: const [
              _BrandHero(), SizedBox(height: 28), AuthForm(),
              SizedBox(height: 18),
              Center(child: Text('A little progress every day adds up.',
                style: TextStyle(color: Color(0xFF8A849D), fontSize: 12))),
            ],
          ),
        ))),
      ),
    );
  }
}

class _BrandHero extends StatelessWidget {
  const _BrandHero();
  @override
  Widget build(BuildContext context) => Column(children: [
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 42, height: 42,
        decoration: BoxDecoration(color: AppTheme.violet, borderRadius: BorderRadius.circular(15)),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 27)),
      const SizedBox(width: 10),
      const Text('TodoList', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -.6)),
    ]),
    const SizedBox(height: 28),
    Container(height: 142, width: 142,
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .72),
        shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppTheme.violet.withValues(alpha: .12), blurRadius: 30)]),
      child: const Icon(Icons.event_note_rounded, size: 76, color: AppTheme.violet)),
    const SizedBox(height: 22),
    Text('Make today count.', textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.2)),
    const SizedBox(height: 8),
    Text('Organise your tasks and stay on top of your goals.',
      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
  ]);
}
