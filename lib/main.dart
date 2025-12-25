import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'presentation/providers/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Create container for pre-initialization
  final container = ProviderContainer();

  // Initialize repositories
  await _initializeRepositories(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const MiniRogueApp(),
    ),
  );
}

Future<void> _initializeRepositories(ProviderContainer container) async {
  // Initialize save repository
  final saveRepo = container.read(saveRepositoryProvider);
  await saveRepo.init();

  // Initialize records repository
  final recordsRepo = container.read(recordsRepositoryProvider);
  await recordsRepo.init();

  // Initialize settings repository
  final settingsRepo = container.read(settingsRepositoryProvider);
  await settingsRepo.init();
}
