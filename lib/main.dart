import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/hive_constants.dart';
import 'data/models/collection_model.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0F172A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(CollectionModelAdapter());

  // Open Hive boxes
  await Hive.openBox<String>(HiveConstants.savedPromptsBox);
  await Hive.openBox<String>(HiveConstants.likedPromptsBox);
  await Hive.openBox<CollectionModel>(HiveConstants.collectionsBox);
  await Hive.openBox<String>(HiveConstants.recentSearchesBox);
  await Hive.openBox<String>(HiveConstants.recentlyViewedBox);

  // Initialize SharedPreferences
  await SharedPreferences.getInstance();

  runApp(
    const ProviderScope(
      child: PromptBroApp(),
    ),
  );
}
