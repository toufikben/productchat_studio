import 'dart:convert';
import 'dart:io';

import 'storage_service.dart';

class HistoryEntry {
  const HistoryEntry({
    required this.path,
    required this.operation,
    required this.createdAt,
    this.id = '',
    this.originalPath,
    this.operations = const [],
    this.parameters = const {},
    this.modelVersions = const {},
    this.fidelityStatus,
    this.exportFormat,
    this.width,
    this.height,
    this.status = 'completed',
  });

  final String path;
  final String operation;
  final DateTime createdAt;
  final String id;
  final String? originalPath;
  final List<String> operations;
  final Map<String, dynamic> parameters;
  final Map<String, String> modelVersions;
  final String? fidelityStatus;
  final String? exportFormat;
  final int? width;
  final int? height;
  final String status;

  Map<String, Object?> toJson() => {
        'id':
            id.isEmpty ? '${createdAt.microsecondsSinceEpoch}:$operation' : id,
        'path': path,
        'operation': operation,
        'createdAt': createdAt.toIso8601String(),
        'originalPath': originalPath,
        'operations': operations,
        'parameters': parameters,
        'modelVersions': modelVersions,
        'fidelityStatus': fidelityStatus,
        'exportFormat': exportFormat,
        'width': width,
        'height': height,
        'status': status,
      };

  static HistoryEntry? fromJson(Object? value) {
    if (value is! Map) return null;
    final path = value['path'];
    final operation = value['operation'];
    final createdAt = value['createdAt'];
    if (path is! String ||
        path.isEmpty ||
        operation is! String ||
        createdAt is! String) return null;
    final parsed = DateTime.tryParse(createdAt);
    if (parsed == null) return null;
    final ops = value['operations'];
    final params = value['parameters'];
    final models = value['modelVersions'];
    return HistoryEntry(
      id: value['id'] is String ? value['id'] as String : '',
      path: path,
      operation: operation,
      createdAt: parsed,
      originalPath: value['originalPath'] is String
          ? value['originalPath'] as String
          : null,
      operations: ops is List
          ? ops.whereType<String>().toList(growable: false)
          : const [],
      parameters: params is Map ? Map<String, dynamic>.from(params) : const {},
      modelVersions: models is Map
          ? models
              .map((key, value) => MapEntry(key.toString(), value.toString()))
          : const {},
      fidelityStatus: value['fidelityStatus'] is String
          ? value['fidelityStatus'] as String
          : null,
      exportFormat: value['exportFormat'] is String
          ? value['exportFormat'] as String
          : null,
      width: (value['width'] as num?)?.toInt(),
      height: (value['height'] as num?)?.toInt(),
      status:
          value['status'] is String ? value['status'] as String : 'completed',
    );
  }
}

class HistoryService {
  HistoryService({StorageService? storage})
      : _storage = storage ?? storageService;

  static const key = 'history.entries.v1';
  static const freeVisibleLimit = 5;
  static const retentionLimit = 100;
  final StorageService _storage;

  List<HistoryEntry> all() {
    final versioned = _storage.getVersionedJson(key);
    final raw = versioned == null ? _storage.getString(key) : null;
    final value = versioned?['entries'] ?? (raw == null ? null : _decode(raw));
    if (value is! List) return const [];
    return value
        .map(HistoryEntry.fromJson)
        .whereType<HistoryEntry>()
        .toList(growable: false);
  }

  List<HistoryEntry> visible({required bool isPro}) {
    final entries = all();
    return isPro
        ? entries
        : entries.take(freeVisibleLimit).toList(growable: false);
  }

  Future<void> record({
    required String path,
    required String operation,
    String? originalPath,
    List<String> operations = const [],
    Map<String, dynamic> parameters = const {},
    Map<String, String> modelVersions = const {},
    String? fidelityStatus,
    String? exportFormat,
    int? width,
    int? height,
    String status = 'completed',
  }) async {
    if (path.trim().isEmpty || operation.trim().isEmpty) return;
    final entry = HistoryEntry(
      path: path,
      operation: operation,
      createdAt: DateTime.now(),
      originalPath: originalPath,
      operations: operations.isEmpty ? [operation] : operations,
      parameters: parameters,
      modelVersions: modelVersions,
      fidelityStatus: fidelityStatus,
      exportFormat: exportFormat,
      width: width,
      height: height,
      status: status,
    );
    final entries = [entry, ...all()]
        .take(retentionLimit)
        .map((item) => item.toJson())
        .toList(growable: false);
    await _storage.setVersionedJson(key, {'entries': entries});
  }

  Future<bool> delete(HistoryEntry entry) async {
    final entries = all();
    final removed = entries
        .where((item) =>
            item.path != entry.path || item.createdAt != entry.createdAt)
        .toList();
    if (removed.length == entries.length) return false;
    final file = File(entry.path);
    if (_isManagedOutput(entry.path) && await file.exists())
      await file.delete();
    await _storage.setVersionedJson(key, {
      'entries': removed.map((item) => item.toJson()).toList(growable: false)
    });
    return true;
  }

  Future<void> clear({bool deleteFiles = true}) async {
    if (deleteFiles) {
      for (final entry in all()) {
        final file = File(entry.path);
        if (_isManagedOutput(entry.path) && await file.exists())
          await file.delete();
      }
    }
    await _storage.remove(key);
  }

  static Object? _decode(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// Whether [path] is a file this app created and may therefore delete.
  ///
  /// This is a safety gate, not a convenience: history entries can point at a
  /// path the user picked, and deleting one of those would destroy an original
  /// photograph. Two markers are trusted — the `batch_` prefix and the
  /// free-watermark suffix — because nothing else in the app writes them.
  ///
  /// The directory hints are matched case-insensitively. They previously
  /// included the literal `tmp`, which is correct on Linux/macOS (`/tmp`) but
  /// never matches Windows (`%LOCALAPPDATA%\Temp`), so on Windows the file was
  /// dropped from history while remaining on disk. Deleting the entry but
  /// leaking the file is exactly the failure the user notices: storage grows and
  /// "delete" appears not to work.
  static bool _isManagedOutput(String path) {
    final lower = path.toLowerCase();
    if (lower.contains('_free_watermarked')) return true;
    final fileName = path.split(RegExp(r'[/\\]')).last;
    if (!fileName.startsWith('batch_')) return false;
    const appDirHints = [
      'com.productchat',
      'application support',
      'tmp',
      'temp',
      'cache',
    ];
    return appDirHints.any(lower.contains);
  }
}

final historyService = HistoryService();
