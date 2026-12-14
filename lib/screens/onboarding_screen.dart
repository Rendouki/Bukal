import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

/// Shown once, on first launch: explains the three pillars and asks for a name.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _begin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    await state.completeOnboarding(_nameCtrl.text.trim());
    if (!mounted) return;
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Image.asset(
                  'assets/images/bukal_logo.png',
                  width: 96,
                  height: 96,
                  errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
                      const Icon(Icons.spa, size: 72, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Welcome to Bukal',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Bukal means "spring", a source that never runs dry. '
                  'Draw from it every day.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                ),
              ),
              const SizedBox(height: 24),
              const _PillarTile(
                icon: Icons.spa,
                title: 'Love yourself',
                text: 'Journal, daily affirmations and a gentle self-care checklist.',
                color: AppColors.selfSoft,
                dark: AppColors.selfDark,
              ),
              const SizedBox(height: 12),
              const _PillarTile(
                icon: Icons.elderly,
                title: 'Honor your elders',
                text: 'Keep track of the elders you love and log acts of respect.',
                color: AppColors.eldersSoft,
                dark: AppColors.eldersDark,
              ),
              const SizedBox(height: 12),
              const _PillarTile(
                icon: Icons.eco_rounded,
                title: 'Cherish life',
                text: 'Build a gratitude wall and learn simple ways to be present.',
                color: AppColors.lifeSoft,
                dark: AppColors.lifeDark,
              ),
              const SizedBox(height: 28),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 20,
                  decoration: fieldDecoration(
                    'What should we call you?',
                    hint: 'Your first name or nickname',
                    icon: Icons.person_outline,
                  ),
                  validator: (String? value) {
                    final String v = (value ?? '').trim();
                    if (v.isEmpty) return 'Please enter a name so we can greet you.';
                    if (v.length < 2) return 'Name must be at least 2 characters.';
                    return null;
                  },
                  onFieldSubmitted: (_) => _begin(),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _begin,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Begin my journey'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillarTile extends StatelessWidget {
  const _PillarTile({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
    required this.dark,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final Color dark;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: color,
      borderColor: color,
      child: Row(
        children: <Widget>[
          Icon(icon, size: 32, color: dark),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
