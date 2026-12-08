import 'package:flutter/material.dart';
import 'package:seito_fix_flow/app/app.dart';
import 'package:seito_fix_flow/app/di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies.production();
  runApp(App(dependencies: dependencies));
}
