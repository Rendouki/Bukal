import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/journal_entry.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import 'journal_editor_screen.dart';

/// Self-love journal: list, search by text, filter by mood, swipe to delete.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  String _query = '';
  String? _moodFilter;

  List<JournalEntry> _filtered(List<JournalEntry> all) {
    final String q = _query.trim().toLowerCase();
    return all.where((JournalEntry e) {
      final bool moodOk = _moodFilter == null || e.mood == _moodFilter;
      final bool textOk = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.body.toLowerCase().contains(q);
      return moodOk && textOk;
    }).toList();
  }

  void _openEditor([JournalEntry? entry]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => JournalEditorScreen(entry: entry),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final List<JournalEntry> all = state.journal;
    final List<JournalEntry> shown = _filtered(all);

    return Scaffold(
      appBar: AppBar(title: const Text('Self-Love Journal')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New entry'),
      ),
      body: Column(
        children: <Widget>[
          if (all.isNotEmpty) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: TextField(
                onChanged: (String v) => setState(() => _query = v),
                decoration: fieldDecoration(
                  'Search my entries',
                  icon: Icons.search_rounded,
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All moods'),
                      selected: _moodFilter == null,
                      selectedColor: AppColors.selfSoft,
                      onSelected: (_) => setState(() => _moodFilter = null),
                    ),
                  ),
                  for (final Mood m in kMoods)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${m.emoji} ${m.label}'),
                        selected: _moodFilter == m.key,
                        selectedColor: AppColors.selfSoft,
                        onSelected: (_) => setState(() => _moodFilter = m.key),
                      ),
                    ),
                ],
              ),
            ),
          ],
          Expanded(
            child: all.isEmpty
                ? EmptyState(
                    icon: Icons.edit_note,
                    title: 'Your journal is waiting',
                    message:
                        'Write about your day, your feelings, or something you '
                        'are proud of. This space is only for you.',
                    actionLabel: 'Write my first entry',
                    onAction: () => _openEditor(),
                  )
                : shown.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No entries found',
                        message: 'Try a different word or choose another mood.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (BuildContext context, int i) {
                          final JournalEntry e = shown[i];
                          return _EntryTile(
                            entry: e,
                            onTap: () => _openEditor(e),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.onTap});

  final JournalEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Mood mood = moodFor(entry.mood);
    return Dismissible(
      key: ValueKey<String>(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      confirmDismiss: (DismissDirection _) => confirmDelete(
        context,
        title: 'Delete this entry?',
        message: '"${entry.title}" will be removed from your journal.',
      ),
      onDismissed: (DismissDirection _) {
        final AppState state = context.read<AppState>();
        final JournalEntry removed = entry;
        state.deleteJournal(removed.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Entry deleted'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => state.saveJournal(removed),
              ),
            ),
          );
      },
      child: SoftCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.selfSoft,
                shape: BoxShape.circle,
              ),
              child: Text(mood.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${mood.label} · ${formatDate(entry.createdAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.selfDark,
                      fontWeight: FontWeight.w600,
                    ),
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
