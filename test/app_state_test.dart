import 'package:bukal/models/elder.dart';
import 'package:bukal/models/gratitude_item.dart';
import 'package:bukal/models/journal_entry.dart';
import 'package:bukal/providers/app_state.dart';
import 'package:bukal/services/storage_service.dart';
import 'package:bukal/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

JournalEntry _entry(String id, {String title = 'A good day'}) {
  final DateTime t = DateTime(2026, 12, 1, 9);
  return JournalEntry(
    id: id,
    title: title,
    body: 'I did my best today.',
    mood: 'calm',
    createdAt: t,
    updatedAt: t,
  );
}

Future<AppState> _freshState() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final AppState state = AppState(StorageService());
  await state.load();
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Journal CRUD and storage', () {
    test('create, update, reload from storage, delete', () async {
      final AppState state = await _freshState();

      await state.saveJournal(_entry('1'));
      expect(state.journal.length, 1);

      await state.saveJournal(_entry('1', title: 'Renamed'));
      expect(state.journal.length, 1);
      expect(state.journal.single.title, 'Renamed');

      // A second AppState reads what the first one saved.
      final AppState reloaded = AppState(StorageService());
      await reloaded.load();
      expect(reloaded.journal.single.title, 'Renamed');

      await state.deleteJournal('1');
      expect(state.journal, isEmpty);
    });

    test('entry survives a JSON round trip', () {
      final JournalEntry e = _entry('7');
      final JournalEntry back = JournalEntry.fromJson(e.toJson());
      expect(back.id, '7');
      expect(back.title, e.title);
      expect(back.mood, 'calm');
      expect(back.createdAt, e.createdAt);
    });
  });

  group('Elders and acts of respect', () {
    test('deleting an elder also deletes their acts', () async {
      final AppState state = await _freshState();
      await state.saveElder(Elder(
        id: 'e1',
        name: 'Lola Remedios',
        relationship: 'Lola',
        admire: '',
        favorites: '',
        createdAt: DateTime(2026, 12, 1),
      ));
      await state.addAct(RespectAct(
        id: 'a1',
        elderId: 'e1',
        type: 'visit',
        note: '',
        date: DateTime.now(),
      ));
      expect(state.actsFor('e1').length, 1);
      expect(state.lastActFor('e1')?.type, 'visit');

      await state.deleteElder('e1');
      expect(state.elders, isEmpty);
      expect(state.acts, isEmpty);
    });

    test('actsThisWeek only counts the last 7 days', () async {
      final AppState state = await _freshState();
      await state.addAct(RespectAct(
        id: 'new',
        elderId: 'x',
        type: 'call',
        note: '',
        date: DateTime.now(),
      ));
      await state.addAct(RespectAct(
        id: 'old',
        elderId: 'x',
        type: 'call',
        note: '',
        date: DateTime.now().subtract(const Duration(days: 10)),
      ));
      expect(state.actsThisWeek, 1);
    });
  });

  group('Gratitude and daily checklist', () {
    test('gratitude add, edit and delete', () async {
      final AppState state = await _freshState();
      final GratitudeItem g = GratitudeItem(
        id: 'g1',
        text: 'Warm rice',
        category: 'joy',
        createdAt: DateTime(2026, 12, 2),
      );
      await state.saveGratitude(g);
      await state.saveGratitude(g.copyWith(text: 'Warm rice and family'));
      expect(state.gratitude.single.text, 'Warm rice and family');
      await state.deleteGratitude('g1');
      expect(state.gratitude, isEmpty);
    });

    test('checklist items toggle on and off', () async {
      final AppState state = await _freshState();
      await state.togglePractice('water');
      expect(state.practicesDoneToday.contains('water'), isTrue);
      await state.togglePractice('water');
      expect(state.practicesDoneToday.contains('water'), isFalse);
    });
  });

  group('Date helpers', () {
    test('formatting and keys', () {
      expect(formatDate(DateTime(2026, 12, 13)), 'Dec 13, 2026');
      expect(dateKey(DateTime(2026, 3, 5)), '2026-03-05');
      expect(dayOfYear(DateTime(2026, 12, 13)), 347);
    });

    test('timeAgo wording', () {
      final DateTime now = DateTime(2026, 12, 13, 15);
      expect(timeAgo(DateTime(2026, 12, 13, 8), now: now), 'Today');
      expect(timeAgo(DateTime(2026, 12, 12), now: now), 'Yesterday');
      expect(timeAgo(DateTime(2026, 12, 10), now: now), '3 days ago');
      expect(timeAgo(DateTime(2026, 11, 29), now: now), '2 weeks ago');
    });
  });
}
