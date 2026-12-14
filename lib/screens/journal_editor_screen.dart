import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../models/journal_entry.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

/// Create a new journal entry, or edit / delete an existing one.
class JournalEditorScreen extends StatefulWidget {
  const JournalEditorScreen({super.key, this.entry});

  /// null = creating a new entry.
  final JournalEntry? entry;

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late String _mood;
  late int _promptIndex;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.entry?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.entry?.body ?? '');
    _mood = widget.entry?.mood ?? 'calm';
    _promptIndex = dayOfYear(DateTime.now()) % kJournalPrompts.length;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final DateTime now = DateTime.now();

    final JournalEntry entry = _isEditing
        ? widget.entry!.copyWith(
            title: _titleCtrl.text.trim(),
            body: _bodyCtrl.text.trim(),
            mood: _mood,
            updatedAt: now,
          )
        : JournalEntry(
            id: AppState.newId(),
            title: _titleCtrl.text.trim(),
            body: _bodyCtrl.text.trim(),
            mood: _mood,
            createdAt: now,
            updatedAt: now,
          );

    await state.saveJournal(entry);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Entry updated' : 'Entry saved. Well done!'),
        ),
      );
  }

  Future<void> _delete() async {
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool ok = await confirmDelete(
      context,
      title: 'Delete this entry?',
      message: 'This cannot be undone.',
    );
    if (!ok) return;
    await state.deleteJournal(widget.entry!.id);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Entry deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final String prompt = kJournalPrompts[_promptIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit entry' : 'New entry'),
        actions: <Widget>[
          if (_isEditing)
            IconButton(
              tooltip: 'Delete entry',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SoftCard(
                  color: AppColors.selfSoft,
                  borderColor: AppColors.selfSoft,
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.lightbulb_rounded,
                          color: AppColors.selfDark),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Need an idea?',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.selfDark,
                              ),
                            ),
                            Text(prompt),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _titleCtrl.text = prompt),
                              child: const Text('Use as title'),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'New prompt',
                        icon: const Icon(Icons.refresh_rounded,
                            color: AppColors.selfDark),
                        onPressed: () => setState(() {
                          _promptIndex =
                              (_promptIndex + 1) % kJournalPrompts.length;
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleCtrl,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: fieldDecoration('Title', icon: Icons.title_rounded),
                  validator: (String? v) => (v == null || v.trim().isEmpty)
                      ? 'Please give your entry a title.'
                      : null,
                ),
                const SizedBox(height: 8),
                const Text(
                  'How are you feeling?',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final Mood m in kMoods)
                      ChoiceChip(
                        label: Text('${m.emoji} ${m.label}'),
                        selected: _mood == m.key,
                        selectedColor: AppColors.selfSoft,
                        onSelected: (_) => setState(() => _mood = m.key),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bodyCtrl,
                  minLines: 6,
                  maxLines: 12,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: fieldDecoration(
                    'Write freely...',
                    hint: 'Be gentle with yourself. No one is grading this.',
                  ),
                  validator: (String? v) {
                    final String t = (v ?? '').trim();
                    if (t.isEmpty) return 'Write at least a few words.';
                    if (t.length < 5) return 'Please write a little more (5+ characters).';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(_isEditing ? 'Save changes' : 'Save entry'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
