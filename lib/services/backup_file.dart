import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Opens the system file chooser and returns the chosen backup's text, or
/// null when nothing was picked. Android grants access to that one file, so
/// the app never asks for storage permission.
class BackupFilePicker {
  static const _channel = MethodChannel('learn_gikuyu/backup_file');

  static Future<String?> pick() async {
    try {
      return await _channel.invokeMethod<String>('pick');
    } on MissingPluginException {
      throw const BackupPickError('Choosing a file is not available here. Paste the backup instead.');
    } on PlatformException catch (e) {
      throw BackupPickError(switch (e.code) {
        'too_large' => 'That file is larger than 20 MB, so it is not a learning backup.',
        'unavailable' => 'This phone has no file chooser. Paste the backup instead.',
        _ => 'That file could not be read. Try choosing it again.',
      });
    }
  }
}

class BackupPickError implements Exception {
  const BackupPickError(this.message);
  final String message;
}

/// When a backup was last saved, kept in a one-line file next to the other
/// small preferences. Missing or unreadable means "never".
class BackupStamp {
  static Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, 'last_backup.txt'));

  static Future<DateTime?> load() async {
    try { return DateTime.tryParse((await (await _file()).readAsString()).trim()); } catch (_) { return null; }
  }

  static Future<void> save(DateTime when) async {
    try {
      final file = await _file();
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(when.toUtc().toIso8601String(), flush: true);
      await temp.rename(file.path);
    } catch (_) { /* only the reminder depends on this */ }
  }
}

final lastBackupProvider = FutureProvider<DateTime?>((_) => BackupStamp.load());

/// The quiet line shown under the backup row in Settings, or null when a
/// backup is recent enough that nothing needs saying.
String? backupReminder(DateTime? last, DateTime now, {int afterDays = 7}) {
  if (last == null) return 'No backup saved yet. A copy keeps your progress safe.';
  final days = now.difference(last).inDays;
  if (days < afterDays) return null;
  return 'Last backup $days days ago. Worth saving a fresh copy.';
}
