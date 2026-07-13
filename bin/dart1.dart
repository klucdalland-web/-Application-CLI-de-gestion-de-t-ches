import 'dart:io';

import 'package:dart1/dart1.dart';

Future<void> main(List<String> arguments) async {
  final exitCode = await runApp(arguments);
  exit(exitCode);
}
