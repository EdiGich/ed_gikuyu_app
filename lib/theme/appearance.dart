import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final appearanceProvider = StateProvider<ThemeMode>((_) => ThemeMode.light);

class AppearanceStore {
  static Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, 'appearance.txt'));
  static Future<ThemeMode> load() async {
    try {
      final value = (await (await _file()).readAsString()).trim();
      return ThemeMode.values.firstWhere((mode) => mode.name == value, orElse: () => ThemeMode.light);
    } catch (_) { return ThemeMode.light; }
  }
  static Future<void> save(ThemeMode mode) async {
    final file = await _file();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(mode.name, flush:true);
    await temp.rename(file.path);
  }
}
