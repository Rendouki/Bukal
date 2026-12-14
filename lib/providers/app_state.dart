import 'package:flutter/foundation.dart';

import '../models/elder.dart';
import '../models/gratitude_item.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';
import '../utils/date_utils.dart';

/// The single source of truth for the app (state management with Provider).
///
/// Screens read data with `context.watch<AppState>()` and change it through
/// the methods below. Every change calls [notifyListeners] so the UI rebuilds,
/// then saves to the device through [StorageService].
class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  bool _loaded = false;
  bool _onboarded = false;
  String _userName = '';
  List<JournalEntry> _journal = <JournalEntry>[];
  List<Elder> _elders = <Elder>[];
  List<RespectAct> _acts = <RespectAct>[];
  List<GratitudeItem> _gratitude = <GratitudeItem>[];
  String _practiceDate = '';
  Set<String> _practicesDone = <String>{};

  // ---- getters ---------------------------------------------------------

  bool get loaded => _loaded;
  bool get onboarded => _onboarded;
  String get userName => _userName;
  List<JournalEntry> get journal => List<JournalEntry>.unmodifiable(_journal);
  List<Elder> get elders => List<Elder>.unmodifiable(_elders);
  List<RespectAct> get acts => List<RespectAct>.unmodifiable(_acts);
  List<GratitudeItem> get gratitude =>
      List<GratitudeItem>.unmodifiable(_gratitude);

  /// Checklist items ticked today (empty again on a new day).
  Set<String> get practicesDoneToday {
    if (_practiceDate != dateKey(DateTime.now())) return <String>{};
    return Set<String>.from(_practicesDone);
  }

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ---- loading ---------------------------------------------------------

  Future<void> load() async {
    _userName = await _storage.loadName();
    _onboarded = await _storage.loadOnboarded();
    _journal = await _storage.loadJournal();
    _elders = await _storage.loadElders();
    _acts = await _storage.loadActs();
    _gratitude = await _storage.loadGratitude();
    _practiceDate = await _storage.loadPracticeDate();
    _practicesDone = (await _storage.loadPracticeDone()).toSet();
    _sortAll();
    _loaded = true;
    notifyListeners();
  }

  void _sortAll() {
    _journal.sort((JournalEntry a, JournalEntry b) =>
        b.createdAt.compareTo(a.createdAt));
    _elders.sort((Elder a, Elder b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _acts.sort((RespectAct a, RespectAct b) => b.date.compareTo(a.date));
    _gratitude.sort((GratitudeItem a, GratitudeItem b) =>
        b.createdAt.compareTo(a.createdAt));
  }

  // ---- profile ---------------------------------------------------------

  Future<void> completeOnboarding(String name) async {
    _userName = name;
    _onboarded = true;
    notifyListeners();
    await _storage.saveName(name);
    await _storage.saveOnboarded(true);
  }

  Future<void> updateName(String name) async {
    _userName = name;
    notifyListeners();
    await _storage.saveName(name);
  }

  // ---- journal (create / read / update / delete) -----------------------

  JournalEntry? journalById(String id) {
    for (final JournalEntry e in _journal) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Adds a new entry, or replaces the one with the same id.
  Future<void> saveJournal(JournalEntry entry) async {
    final int i = _journal.indexWhere((JournalEntry e) => e.id == entry.id);
    if (i >= 0) {
      _journal[i] = entry;
    } else {
      _journal.add(entry);
    }
    _sortAll();
    notifyListeners();
    await _storage.saveJournal(_journal);
  }

  Future<void> deleteJournal(String id) async {
    _journal.removeWhere((JournalEntry e) => e.id == id);
    notifyListeners();
    await _storage.saveJournal(_journal);
  }

  // ---- elders and acts of respect --------------------------------------

  Elder? elderById(String id) {
    for (final Elder e in _elders) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<void> saveElder(Elder elder) async {
    final int i = _elders.indexWhere((Elder e) => e.id == elder.id);
    if (i >= 0) {
      _elders[i] = elder;
    } else {
      _elders.add(elder);
    }
    _sortAll();
    notifyListeners();
    await _storage.saveElders(_elders);
  }

  /// Deletes an elder and every act of respect logged for them.
  Future<void> deleteElder(String id) async {
    _elders.removeWhere((Elder e) => e.id == id);
    _acts.removeWhere((RespectAct a) => a.elderId == id);
    notifyListeners();
    await _storage.saveElders(_elders);
    await _storage.saveActs(_acts);
  }

  List<RespectAct> actsFor(String elderId) {
    return _acts.where((RespectAct a) => a.elderId == elderId).toList();
  }

  RespectAct? lastActFor(String elderId) {
    final List<RespectAct> list = actsFor(elderId);
    return list.isEmpty ? null : list.first;
  }

  /// Acts of respect logged in the last 7 days (today included).
  int get actsThisWeek {
    final DateTime now = DateTime.now();
    return _acts.where((RespectAct a) {
      final int d = daysBetween(a.date, now);
      return d >= 0 && d < 7;
    }).length;
  }

  Future<void> addAct(RespectAct act) async {
    _acts.add(act);
    _sortAll();
    notifyListeners();
    await _storage.saveActs(_acts);
  }

  Future<void> deleteAct(String id) async {
    _acts.removeWhere((RespectAct a) => a.id == id);
    notifyListeners();
    await _storage.saveActs(_acts);
  }

  // ---- gratitude -------------------------------------------------------

  Future<void> saveGratitude(GratitudeItem item) async {
    final int i = _gratitude.indexWhere((GratitudeItem g) => g.id == item.id);
    if (i >= 0) {
      _gratitude[i] = item;
    } else {
      _gratitude.add(item);
    }
    _sortAll();
    notifyListeners();
    await _storage.saveGratitude(_gratitude);
  }

  Future<void> deleteGratitude(String id) async {
    _gratitude.removeWhere((GratitudeItem g) => g.id == id);
    notifyListeners();
    await _storage.saveGratitude(_gratitude);
  }

  // ---- daily self-care checklist ---------------------------------------

  Future<void> togglePractice(String key) async {
    final String today = dateKey(DateTime.now());
    if (_practiceDate != today) {
      _practiceDate = today;
      _practicesDone = <String>{};
    }
    if (!_practicesDone.add(key)) {
      _practicesDone.remove(key);
    }
    notifyListeners();
    await _storage.savePractices(_practiceDate, _practicesDone.toList());
  }

  // ---- reset -----------------------------------------------------------

  Future<void> clearAll() async {
    _userName = '';
    _onboarded = false;
    _journal = <JournalEntry>[];
    _elders = <Elder>[];
    _acts = <RespectAct>[];
    _gratitude = <GratitudeItem>[];
    _practiceDate = '';
    _practicesDone = <String>{};
    notifyListeners();
    await _storage.clearAll();
  }
}
