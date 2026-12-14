import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/elder.dart';
import '../providers/app_state.dart';
import '../theme.dart';

/// Add a new elder, or edit an existing one.
class ElderFormScreen extends StatefulWidget {
  const ElderFormScreen({super.key, this.elder});

  /// null = adding a new elder.
  final Elder? elder;

  @override
  State<ElderFormScreen> createState() => _ElderFormScreenState();
}

class _ElderFormScreenState extends State<ElderFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _admireCtrl;
  late final TextEditingController _favoritesCtrl;
  String? _relationship;

  bool get _isEditing => widget.elder != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.elder?.name ?? '');
    _admireCtrl = TextEditingController(text: widget.elder?.admire ?? '');
    _favoritesCtrl = TextEditingController(text: widget.elder?.favorites ?? '');
    _relationship = widget.elder?.relationship;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _admireCtrl.dispose();
    _favoritesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final AppState state = context.read<AppState>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final Elder elder = _isEditing
        ? widget.elder!.copyWith(
            name: _nameCtrl.text.trim(),
            relationship: _relationship,
            admire: _admireCtrl.text.trim(),
            favorites: _favoritesCtrl.text.trim(),
          )
        : Elder(
            id: AppState.newId(),
            name: _nameCtrl.text.trim(),
            relationship: _relationship!,
            admire: _admireCtrl.text.trim(),
            favorites: _favoritesCtrl.text.trim(),
            createdAt: DateTime.now(),
          );

    await state.saveElder(elder);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Changes saved' : '${elder.name} was added.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit elder' : 'Add an elder')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextFormField(
                  controller: _nameCtrl,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.words,
                  decoration: fieldDecoration(
                    'Name',
                    hint: 'e.g. Lola Remedios',
                    icon: Icons.person_outline,
                  ),
                  validator: (String? v) {
                    final String t = (v ?? '').trim();
                    if (t.isEmpty) return 'Please enter their name.';
                    if (t.length < 2) return 'Name must be at least 2 characters.';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                FormField<String>(
                  initialValue: _relationship,
                  validator: (String? v) => (v == null || v.isEmpty)
                      ? 'Please choose who they are to you.'
                      : null,
                  builder: (FormFieldState<String> field) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Who are they to you?',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final String r in kRelationships)
                              ChoiceChip(
                                label: Text(r),
                                selected: field.value == r,
                                selectedColor: AppColors.eldersSoft,
                                onSelected: (_) {
                                  field.didChange(r);
                                  _relationship = r;
                                },
                              ),
                          ],
                        ),
                        if (field.hasError)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              field.errorText ?? '',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _admireCtrl,
                  maxLength: 200,
                  minLines: 2,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: fieldDecoration(
                    'What I admire about them (optional)',
                    hint: 'Their patience, their cooking, their faith...',
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _favoritesCtrl,
                  maxLength: 150,
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: fieldDecoration(
                    'Things they love (optional)',
                    hint: 'e.g. hot tsaa, old songs, a good story',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(_isEditing ? 'Save changes' : 'Add elder'),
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
