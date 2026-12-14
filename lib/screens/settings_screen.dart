import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'onboarding_screen.dart';

/// Change your name, read about the app, or erase all saved data.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: context.read<AppState>().userName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!_formKey.currentState!.validate()) return;
    final AppState state = context.read<AppState>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    await state.updateName(_nameCtrl.text.trim());
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Name updated')));
  }

  Future<void> _clearAll() async {
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final bool ok = await confirmDelete(
      context,
      title: 'Erase all my data?',
      message:
          'Your journal, elders, acts of respect and gratitude notes will be '
          'permanently deleted from this device.',
    );
    if (!ok) return;
    await state.clearAll();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            const Text(
              'Your name',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _nameCtrl,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                decoration: fieldDecoration('Name', icon: Icons.person_outline),
                validator: (String? v) {
                  final String t = (v ?? '').trim();
                  if (t.isEmpty) return 'Please enter a name.';
                  if (t.length < 2) return 'Name must be at least 2 characters.';
                  return null;
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveName,
                child: const Text('Save name'),
              ),
            ),
            const SizedBox(height: 24),
            const SoftCard(
              color: AppColors.selfSoft,
              borderColor: AppColors.selfSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'About Bukal',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.selfDark,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Bukal is a small companion for three everyday habits: '
                    'loving yourself, honoring your elders and appreciating life. '
                    'Everything you write stays on this device.',
                    style: TextStyle(height: 1.4),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Version 1.0.0 · PC16 Mobile Development final project',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Bukal is not a substitute for professional care. If you feel '
                    'overwhelmed or unsafe, please talk to someone you trust or '
                    'a mental-health professional.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade700),
                ),
                onPressed: _clearAll,
                icon: const Icon(Icons.delete_forever_rounded),
                label: const Text('Erase all my data'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
