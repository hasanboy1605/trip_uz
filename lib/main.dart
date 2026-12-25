import 'package:flutter/material.dart';
import 'package:trip_uz/src/core/app/app.dart';
import 'package:trip_uz/src/core/utils/hive_service.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const App());
}
