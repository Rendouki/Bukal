import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/elder.dart';
import '../models/gratitude_item.dart';
import '../models/journal_entry.dart';

/// Reads and writes everything the app stores on the device.
///
/// Data is kept locally with `shared_preferences`. Each collection
/// (journal, elders, acts, gratitude) is saved as one JSON string.
class StorageService {
  static const String _kName = 'user_name';
  static const String _kOnboarded = 'onboarded';
  static const String _kJournal = 'journal_entries';
  static const String _kElders = 'elders';
  static const String _kActs = 'respect_acts';
  static const String _kGratitude = 'gratitude_items';
  static const String _kPracticeDate = 'practice_date';
  static const String _kPracticeDone = 'practice_done';

  // ---- generic helpers -------------------------------------------------

  Future<List<T>> _load<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <T>[];
    final List<T> result = <T>[];
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final dynamic item in decoded) {
          if (item is Map) {
            try {
              result.add(fromJson(Map<String, dynamic>.from(item)));
            } catch (_) {
              // Skip a damaged record instead of crashing the whole app.
            }
          }
        }
      }
    } catch (_) {
      // Corrupted JSON: start with an empty list.
    }
    return result;
  }

  Future<void> _save<T>(
    String key,
    List<T> items,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items.map(toJson).toList()));
  }

  // ---- profile ---------------------------------------------------------

  Future<String> loadName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kName) ?? '';
  }

  Future<void> saveName(String name) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name);
  }

  Future<bool> loadOnboarded() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboarded) ?? false;
  }

  Future<void> saveOnboarded(bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboarded, value);
  }

  // ---- collections -----------------------------------------------------

  Future<List<JournalEntry>> loadJournal() =>
      _load<JournalEntry>(_kJournal, JournalEntry.fromJson);

  Future<void> saveJournal(List<JournalEntry> items) =>
      _save<JournalEntry>(_kJournal, items, (JournalEntry e) => e.toJson());

  Future<List<Elder>> loadElders() => _load<Elder>(_kElders, Elder.fromJson);

  Future<void> saveElders(List<Elder> items) =>
      _save<Elder>(_kElders, items, (Elder e) => e.toJson());

  Future<List<RespectAct>> loadActs() =>
      _load<RespectAct>(_kActs, RespectAct.fromJson);

  Future<void> saveActs(List<RespectAct> items) =>
      _save<RespectAct>(_kActs, items, (RespectAct e) => e.toJson());

  Future<List<GratitudeItem>> loadGratitude() =>
      _load<GratitudeItem>(_kGratitude, GratitudeItem.fromJson);

  Future<void> saveGratitude(List<GratitudeItem> items) =>
      _save<GratitudeItem>(_kGratitude, items, (GratitudeItem e) => e.toJson());

  // ---- daily checklist -------------------------------------------------

  Future<String> loadPracticeDate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kPracticeDate) ?? '';
  }

  Future<List<String>> loadPracticeDone() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kPracticeDone) ?? <String>[];
  }

  Future<void> savePractices(String date, List<String> done) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPracticeDate, date);
    await prefs.setStringList(_kPracticeDone, done);
  }

  // ---- reset -----------------------------------------------------------

  Future<void> clearAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
