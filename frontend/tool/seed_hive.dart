import 'dart:io';

import 'package:hive/hive.dart';

Future<void> main(List<String> args) async {
  if (args.length < 4) {
    stderr.writeln('usage: seed_hive.dart <documents-dir> <access> <refresh> <locale>');
    exit(64);
  }

  Hive.init(args[0]);
  final box = await Hive.openBox('settings');
  await box.put('themeId', 'light');
  await box.put('locale', args[3]);
  await box.put('access_token', args[1]);
  await box.put('refresh_token', args[2]);
  await box.close();
  stdout.writeln('seeded ${args[0]}');
}
