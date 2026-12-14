import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gratitude_item.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

/// The Gratitude Wall: short notes about what the user appreciates.
class GratitudeScreen extends StatefulWidget {
  const GratitudeScreen({super.key});

  @override
  State<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends State<GratitudeScreen> {
  String? _filter;

  void _openSheet([GratitudeItem? item]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => _GratitudeSheet(item: item),
    );
  }

  Future<void> _delete(GratitudeItem item) async {
    final AppState state = context.read<AppState>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool ok = await confirmDelete(
      context,
      title: 'Delete this note?',
      message: 'It will be removed from your gratitude wall.',
    );
    if (!ok) return;
    await state.deleteGratitude(item.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Note deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final List<GratitudeItem> all = state.gratitude;
    final List<GratitudeItem> shown = _filter == null
        ? all
        : all.where((GratitudeItem g) => g.category == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Gratitude Wall')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _openSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('I am grateful for...'),
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: Icons.favorite_rounded,
              title: 'Start your gratitude wall',
              message:
                  'Write down the people, moments and little things that make '
                  'your life good. They add up.',
              actionLabel: 'Add my first note',
              onAction: () => _openSheet(),
            )
          : Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: SoftCard(
                    color: AppColors.lifeSoft,
                    borderColor: AppColors.lifeSoft,
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.favorite_rounded,
                            color: AppColors.lifeDark),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'You have counted ${all.length} '
                            '${all.length == 1 ? 'blessing' : 'blessings'}.',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.lifeDark,
                            ),
                          ),
                        ),
                      ],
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
                          label: const Text('All'),
                          selected: _filter == null,
                          selectedColor: AppColors.lifeSoft,
                          onSelected: (_) => setState(() => _filter = null),
                        ),
                      ),
                      for (final GratitudeCategory c in kGratitudeCategories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c.label),
                            selected: _filter == c.key,
                            selectedColor: c.soft,
                            onSelected: (_) => setState(() => _filter = c.key),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: shown.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'Nothing here yet',
                          message: 'You have no notes in this category.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                          itemCount: shown.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (BuildContext context, int i) {
                            final GratitudeItem g = shown[i];
                            final GratitudeCategory c =
                                gratitudeCategoryFor(g.category);
                            return SoftCard(
                              color: c.soft,
                              borderColor: c.soft,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 4, 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Icon(c.icon, color: c.dark),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          g.text,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            height: 1.35,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${c.label} · ${timeAgo(g.createdAt)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: c.dark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    tooltip: 'More',
                                    icon: const Icon(Icons.more_vert),
                                    onSelected: (String v) {
                                      if (v == 'edit') _openSheet(g);
                                      if (v == 'delete') _delete(g);
                                    },
                                    itemBuilder: (BuildContext ctx) =>
                                        const <PopupMenuEntry<String>>[
                                      PopupMenuItem<String>(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

/// Bottom sheet to add or edit a gratitude note.
class _GratitudeSheet extends StatefulWidget {
  const _GratitudeSheet({this.item});

  final GratitudeItem? item;

  @override
  State<_GratitudeSheet> createState() => _GratitudeSheetState();
}

class _GratitudeSheetState extends State<_GratitudeSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _textCtrl;
  late String _category;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.item?.text ?? '');
    _category = widget.item?.category ?? 'joy';
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final GratitudeItem item = _isEditing
        ? widget.item!.copyWith(
            text: _textCtrl.text.trim(),
            category: _category,
          )
        : GratitudeItem(
            id: AppState.newId(),
            text: _textCtrl.text.trim(),
            category: _category,
            createdAt: DateTime.now(),
          );

    await state.saveGratitude(item);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Note updated' : 'Added to your wall. 💛'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _isEditing ? 'Edit note' : 'Today I am grateful for...',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _textCtrl,
                maxLength: 140,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: fieldDecoration(
                  'My gratitude note',
                  hint: 'e.g. Lola\'s warm arroz caldo on a rainy day',
                ),
                validator: (String? v) {
                  final String t = (v ?? '').trim();
                  if (t.isEmpty) return 'Please write what you are grateful for.';
                  if (t.length < 3) return 'Please write a little more.';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final GratitudeCategory c in kGratitudeCategories)
                    ChoiceChip(
                      avatar: Icon(c.icon, size: 18, color: c.dark),
                      label: Text(c.label),
                      selected: _category == c.key,
                      selectedColor: c.soft,
                      onSelected: (_) => setState(() => _category = c.key),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_isEditing ? 'Save changes' : 'Add to my wall'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
