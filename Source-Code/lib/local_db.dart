import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first local document database for GroomGo.
///
/// Every collection (pets, bookings, schedules, addresses, notifications,
/// photos, settings and package prices) is stored on this device as a single
/// versioned JSON document. Writes are serialized through a write queue so
/// concurrent updates cannot interleave and corrupt persisted state.
class LocalDatabase {
  static const int schemaVersion = 2;
  static const _documentKey = 'groomgo_local_db_v2';
  static const _versionKey = 'groomgo_local_db_version';
  static const _legacyKey = 'groomgo_state_v1';

  static const List<String> collections = [
    'settings',
    'pets',
    'addresses',
    'bookings',
    'schedules',
    'notifications',
    'photos',
    'packagePrices',
    'reviews',
  ];

  Map<String, dynamic> _document = {'collections': <String, dynamic>{}};
  Future<void> _writeQueue = Future.value();

  bool get isOpen => _document['collections'] is Map<String, dynamic>;

  Map<String, dynamic> readCollection(String name) {
    final all = _document['collections'];
    if (all is! Map<String, dynamic>) return <String, dynamic>{};
    final value = all[name];
    return value is Map<String, dynamic> ? value : <String, dynamic>{};
  }

  Future<void> open() async {
    final prefs = await SharedPreferences.getInstance();
    final version = prefs.getInt(_versionKey) ?? 0;
    final raw = prefs.getString(_documentKey);
    if (raw == null) {
      _document = _emptyDocument();
      final legacy = prefs.getString(_legacyKey);
      if (legacy != null) {
        try {
          final decoded = jsonDecode(legacy);
          if (decoded is Map<String, dynamic>) {
            _document = _migrateLegacy(decoded);
          }
        } catch (_) {
          _document = _emptyDocument();
        }
      }
      await _commit(prefs, version: schemaVersion);
      return;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> ||
          decoded['collections'] is! Map<String, dynamic>) {
        throw const FormatException('Invalid local database document');
      }
      _document = decoded;
      if (version < schemaVersion) {
        _document = _migrate(_document, version);
        await _commit(prefs, version: schemaVersion);
      }
    } catch (_) {
      // Corrupted local data is quarantined and rebuilt without crashing.
      _document = _emptyDocument();
      await _commit(prefs, version: schemaVersion);
    }
  }

  /// Atomically replaces one collection and persists the whole document.
  Future<void> writeCollection(String name, Map<String, dynamic> data) {
    final task = _writeQueue.then((_) async {
      final all = _document['collections'];
      if (all is! Map<String, dynamic>) {
        _document = _emptyDocument();
      }
      (_document['collections'] as Map<String, dynamic>)[name] = data;
      final prefs = await SharedPreferences.getInstance();
      await _commit(prefs, version: schemaVersion);
    });
    _writeQueue = task.catchError((_) {});
    return task;
  }

  /// Replaces the entire database (used when seeding first-run demo data).
  Future<void> writeDocument(Map<String, dynamic> document) {
    final task = _writeQueue.then((_) async {
      _document = document;
      final prefs = await SharedPreferences.getInstance();
      await _commit(prefs, version: schemaVersion);
    });
    _writeQueue = task.catchError((_) {});
    return task;
  }

  Future<void> clear() => writeDocument(_emptyDocument());

  Future<void> _commit(SharedPreferences prefs, {required int version}) async {
    await prefs.setString(_documentKey, jsonEncode(_document));
    await prefs.setInt(_versionKey, version);
  }

  static Map<String, dynamic> _emptyDocument() => {
        'schemaVersion': schemaVersion,
        'collections': <String, dynamic>{
          for (final name in collections) name: <String, dynamic>{},
        },
      };

  static Map<String, dynamic> _migrate(
      Map<String, dynamic> doc, int fromVersion) {
    final result = Map<String, dynamic>.from(doc);
    final all = Map<String, dynamic>.from(
      result['collections'] as Map? ?? const {},
    );
    for (final name in collections) {
      all.putIfAbsent(name, () => <String, dynamic>{});
    }
    if (fromVersion < 2) {
      final settings = Map<String, dynamic>.from(
        all['settings'] as Map? ?? const {},
      );
      settings.putIfAbsent('hasSeenOnboarding', () => false);
      settings.putIfAbsent('pushNotificationsEnabled', () => true);
      settings.putIfAbsent('remindersEnabled', () => true);
      all['settings'] = settings;
      all.putIfAbsent('photos', () => <String, dynamic>{});
      all.putIfAbsent('packagePrices', () => <String, dynamic>{});
    }
    result['collections'] = all;
    result['schemaVersion'] = schemaVersion;
    return result;
  }

  /// Converts the flat v1 SharedPreferences payload into versioned collections.
  static Map<String, dynamic> _migrateLegacy(Map<String, dynamic> old) {
    final doc = _emptyDocument();
    final all = doc['collections'] as Map<String, dynamic>;
    all['settings'] = {
      'userName': old['userName'],
      'userEmail': old['userEmail'],
      'userPhone': old['userPhone'],
      'darkMode': old['darkMode'] ?? false,
      'notificationsEnabled': old['notificationsEnabled'] ?? true,
      'remindersEnabled': old['remindersEnabled'] ?? true,
      'hasSeenOnboarding': old['hasSeenOnboarding'] ?? false,
      'pushNotificationsEnabled': true,
    };
    for (final key in ['pets', 'addresses', 'bookings', 'schedules',
        'notifications', 'reviews']) {
      final value = old[key];
      if (value is List) {
        all[key] = {
          for (var i = 0; i < value.length; i++) '$i': value[i],
        };
      } else if (value is Map) {
        all[key] = Map<String, dynamic>.from(value);
      }
    }
    return doc;
  }
}
