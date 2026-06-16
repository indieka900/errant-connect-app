import 'package:errantconnect_mobile/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // The app can still run with --dart-define or the built-in default.
  }
  runApp(const ProviderScope(child: ErrandConnectApp()));
}
