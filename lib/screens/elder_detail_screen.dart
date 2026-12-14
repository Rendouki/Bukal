import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/elder.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import 'elder_form_screen.dart';

/// One elder: profile card, "log an act of respect" and the history of acts.
class ElderDetailScreen extends StatelessWidget {
  const ElderDetailScreen({super.key, required this.elderId});

  final String elderId;

  Future<void> _deleteElder(BuildContext context, Elder elder) async {
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool ok = await confirmDelete(
      context,
      title: 'Remove ${elder.name}?',
      message: 'Their profile and all logged acts of respect will be deleted.',
    );
    if (!ok) return;
    navigator.pop();
    // Wait for the close animation so this page does not flash blank.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await state.deleteElder(elder.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${elder.name} was removed.')));
  }

  void _openActSheet(BuildContext context, Elder elder) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => _LogActSheet(elder: elder),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final Elder? elder = state.elderById(elderId);

    // The elder was just deleted; the screen is closing.
    if (elder == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final List<RespectAct> acts = state.actsFor(elder.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(elder.name),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ElderFormScreen(elder: elder),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _deleteElder(context, elder),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _openActSheet(context, elder),
        icon: const Icon(Icons.volunteer_activism),
        label: const Text('Log an act of respect'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: <Widget>[
          SoftCard(
            color: AppColors.eldersSoft,
            borderColor: AppColors.eldersSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Text(
                        elder.name.isEmpty ? '?' : elder.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.eldersDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            elder.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${elder.relationship} · ${acts.length} '
                            '${acts.length == 1 ? 'act' : 'acts'} of respect',
                            style: const TextStyle(
                              color: AppColors.eldersDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (elder.admire.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  const Text(
                    'What I admire',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.eldersDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(elder.admire),
                ],
                if (elder.favorites.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  const Text(
                    'Things they love',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.eldersDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(elder.favorites),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Acts of respect',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (acts.isEmpty)
            const SoftCard(
              child: Text(
                'Nothing logged yet. Even a short call or a "mano po" counts. '
                'Tap the button below to log your first one.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          else
            for (final RespectAct a in acts) ...<Widget>[
              _ActTile(act: a),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _ActTile extends StatelessWidget {
  const _ActTile({required this.act});

  final RespectAct act;

  @override
  Widget build(BuildContext context) {
    final ActType type = actTypeFor(act.type);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            backgroundColor: AppColors.eldersSoft,
            child: Icon(type.icon, color: AppColors.eldersDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  type.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (act.note.isNotEmpty)
                  Text(
                    act.note,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                Text(
                  formatDate(act.date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.eldersDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete this log',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final AppState state = context.read<AppState>();
              final bool ok = await confirmDelete(
                context,
                title: 'Delete this log?',
                message: 'This act of respect will be removed from the history.',
              );
              if (ok) await state.deleteAct(act.id);
            },
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for logging a new act of respect.
class _LogActSheet extends StatefulWidget {
  const _LogActSheet({required this.elder});

  final Elder elder;

  @override
  State<_LogActSheet> createState() => _LogActSheetState();
}

class _LogActSheetState extends State<_LogActSheet> {
  final TextEditingController _noteCtrl = TextEditingController();
  String? _type;
  DateTime _date = DateTime.now();
  bool _showTypeError = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_type == null) {
      setState(() => _showTypeError = true);
      return;
    }
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    await state.addAct(
      RespectAct(
        id: AppState.newId(),
        elderId: widget.elder.id,
        type: _type!,
        note: _noteCtrl.text.trim(),
        date: _date,
      ),
    );
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Logged. ${widget.elder.name} is lucky to have you.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'How did you honor ${widget.elder.name}?',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final ActType t in kActTypes)
                  ChoiceChip(
                    avatar: Icon(t.icon, size: 18, color: AppColors.eldersDark),
                    label: Text(t.label),
                    selected: _type == t.key,
                    selectedColor: AppColors.eldersSoft,
                    onSelected: (_) => setState(() {
                      _type = t.key;
                      _showTypeError = false;
                    }),
                  ),
              ],
            ),
            if (_showTypeError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Please choose what you did.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteCtrl,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration(
                'Note (optional)',
                hint: 'e.g. She told me about her school days',
              ),
            ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded),
              label: Text('Date: ${formatDate(_date)}'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
