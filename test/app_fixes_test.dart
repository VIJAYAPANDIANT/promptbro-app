import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:promptbro/core/constants/app_colors.dart';
import 'package:promptbro/core/constants/hive_constants.dart';
import 'package:promptbro/core/services/hive_service.dart';
import 'package:promptbro/core/services/prefs_service.dart';
import 'package:promptbro/core/theme/app_theme.dart';
import 'package:promptbro/data/datasources/local_data_source.dart';
import 'package:promptbro/data/models/collection_model.dart';
import 'package:promptbro/data/repositories/prompt_repository.dart';
import 'package:promptbro/features/collections/collection_detail_screen.dart';
import 'package:promptbro/features/collections/collections_screen.dart';
import 'package:promptbro/features/library/library_screen.dart';
import 'package:promptbro/features/settings/settings_screen.dart';
import 'package:promptbro/shared/widgets/collection_cover_image.dart';

class _InMemoryHiveService extends HiveService {
  final Set<String> _saved = {};
  final Set<String> _liked = {};
  final List<String> _recent = [];
  final List<String> _searches = [];
  final Map<String, CollectionModel> _collections = {};

  @override
  void savePrompt(String promptId) => _saved.add(promptId);

  @override
  void unsavePrompt(String promptId) => _saved.remove(promptId);

  @override
  bool isPromptSaved(String promptId) => _saved.contains(promptId);

  @override
  List<String> getSavedPromptIds() => _saved.toList();

  @override
  void likePrompt(String promptId) => _liked.add(promptId);

  @override
  void unlikePrompt(String promptId) => _liked.remove(promptId);

  @override
  bool isPromptLiked(String promptId) => _liked.contains(promptId);

  @override
  List<String> getLikedPromptIds() => _liked.toList();

  @override
  Future<void> addRecentlyViewed(String promptId) async {
    _recent.remove(promptId);
    _recent.insert(0, promptId);
    if (_recent.length > 20) _recent.removeLast();
  }

  @override
  List<String> getRecentlyViewedIds() => List.unmodifiable(_recent);

  @override
  Future<void> addRecentSearch(String query) async {
    _searches.remove(query);
    _searches.insert(0, query);
    if (_searches.length > 10) _searches.removeLast();
  }

  @override
  void removeRecentSearch(String query) => _searches.remove(query);

  @override
  void clearRecentSearches() => _searches.clear();

  @override
  List<String> getRecentSearches() => List.unmodifiable(_searches);

  @override
  void saveCollection(CollectionModel collection) =>
      _collections[collection.id] = collection;

  @override
  void deleteCollection(String id) => _collections.remove(id);

  @override
  List<CollectionModel> getCollections() => _collections.values.toList();

  @override
  CollectionModel? getCollection(String id) => _collections[id];

  @override
  void addPromptToCollection(String collectionId, String promptId) {
    final col = _collections[collectionId];
    if (col != null) {
      _collections[collectionId] = col.copyWith(
        promptIds: [...col.promptIds, promptId],
        updatedAt: DateTime.now().toIso8601String(),
      );
    }
  }

  @override
  void removePromptFromCollection(String collectionId, String promptId) {
    final col = _collections[collectionId];
    if (col != null) {
      _collections[collectionId] = col.copyWith(
        promptIds: col.promptIds.where((id) => id != promptId).toList(),
        updatedAt: DateTime.now().toIso8601String(),
      );
    }
  }

  @override
  Future<void> clearAll() async {
    _saved.clear();
    _liked.clear();
    _recent.clear();
    _searches.clear();
    _collections.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Hive persistence & reactive notifiers', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('promptbro_hive_test_');
      Hive.init(tempDir.path);
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(CollectionModelAdapter());
      }
      await Hive.openBox<String>(HiveConstants.savedPromptsBox);
      await Hive.openBox<String>(HiveConstants.likedPromptsBox);
      await Hive.openBox<CollectionModel>(HiveConstants.collectionsBox);
      await Hive.openBox<String>(HiveConstants.recentSearchesBox);
      await Hive.openBox<String>(HiveConstants.recentlyViewedBox);
    });

    tearDownAll(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('SavedPromptIdsNotifier persists saved IDs to Hive', () async {
      final hiveService = HiveService();
      final notifier = SavedPromptIdsNotifier(hiveService);

      notifier.toggle('img_001');
      notifier.toggle('img_002');
      expect(notifier.state, ['img_002', 'img_001']);
      expect(hiveService.isPromptSaved('img_001'), isTrue);
      expect(hiveService.isPromptSaved('img_002'), isTrue);

      notifier.toggle('img_001');
      expect(notifier.state, ['img_002']);
      expect(hiveService.isPromptSaved('img_001'), isFalse);

      await hiveService.clearAll();
    });
  });

  group('UI & theme widget tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Saving prompts updates LibraryScreen immediately', (tester) async {
      final container = ProviderContainer(
        overrides: [
          hiveServiceProvider.overrideWithValue(_InMemoryHiveService()),
        ],
      );
      addTearDown(container.dispose);

      await tester.runAsync(() => container.read(localDataSourceProvider).getPrompts());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const LibraryScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('No saved prompts yet'), findsOneWidget);

      container.read(savedPromptIdsProvider.notifier).toggle('img_001');
      container.read(savedPromptIdsProvider.notifier).toggle('img_002');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('No saved prompts yet'), findsNothing);
      expect(find.text('Cinematic Golden Hour Portrait'), findsOneWidget);
      expect(find.text('Neon Cyberpunk Street Scene'), findsOneWidget);

      container.read(savedPromptIdsProvider.notifier).toggle('img_001');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Cinematic Golden Hour Portrait'), findsNothing);
      expect(find.text('Neon Cyberpunk Street Scene'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('Switching to Light Mode updates theme and scaffold colors', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              final mode = ref.watch(themeModeProvider);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: mode,
                home: const SettingsScreen(),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      Scaffold darkScaffold = tester.widget(find.byType(Scaffold));
      expect(darkScaffold.backgroundColor, const Color(AppColors.background));

      await tester.tap(find.text('Light Mode'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      Scaffold lightScaffold = tester.widget(find.byType(Scaffold));
      expect(lightScaffold.backgroundColor, const Color(AppColors.lightBackground));
      final context = tester.element(find.byType(SettingsScreen));
      expect(Theme.of(context).brightness, Brightness.light);
      expect(Theme.of(context).colorScheme.surface, const Color(AppColors.lightSurface));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('Collections dialog exposes image option and renders cover image', (tester) async {
      const tinyPngDataUri =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
      final hiveService = _InMemoryHiveService();
      final container = ProviderContainer(
        overrides: [
          hiveServiceProvider.overrideWithValue(hiveService),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            home: const CollectionsScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Create Collection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('New Collection'), findsOneWidget);
      expect(find.text('Cover Image (optional)'), findsOneWidget);
      expect(find.text('Choose Image'), findsOneWidget);
      expect(find.text('Or paste image URL (https://...)'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Collection name'),
        'My Visual Board',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Or paste image URL (https://...)'),
        tinyPngDataUri,
      );
      await tester.tap(find.text('Create'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('My Visual Board'), findsOneWidget);
      expect(find.byType(CollectionCoverImage), findsOneWidget);
      final collections = container.read(collectionsNotifierProvider);
      expect(collections.length, 1);
      expect(collections.first.coverImage, tinyPngDataUri);

      // Clearing cover image works via updateCoverImage(..., null)
      container
          .read(collectionsNotifierProvider.notifier)
          .updateCoverImage(collections.first.id, null);
      await tester.pump();
      expect(container.read(collectionsNotifierProvider).first.coverImage, isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('CollectionDetailScreen opens board prompts and removes prompt', (tester) async {
      final hiveService = _InMemoryHiveService();
      hiveService.saveCollection(
        CollectionModel(
          id: 'col_detail_1',
          name: 'Cinematic Picks',
          description: 'Best shots',
          promptIds: ['img_001', 'img_002'],
          createdAt: '2026-12-30T00:00:00Z',
          updatedAt: '2026-12-30T00:00:00Z',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          hiveServiceProvider.overrideWithValue(hiveService),
        ],
      );
      addTearDown(container.dispose);

      await tester.runAsync(() => container.read(localDataSourceProvider).getPrompts());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const CollectionDetailScreen(collectionId: 'col_detail_1'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Cinematic Picks'), findsOneWidget);
      expect(find.text('2 prompts'), findsOneWidget);
      expect(find.text('Cinematic Golden Hour Portrait'), findsOneWidget);
      expect(find.text('Neon Cyberpunk Street Scene'), findsOneWidget);

      container
          .read(collectionsNotifierProvider.notifier)
          .removePrompt('col_detail_1', 'img_001');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('1 prompts'), findsOneWidget);
      expect(find.text('Cinematic Golden Hour Portrait'), findsNothing);
      expect(find.text('Neon Cyberpunk Street Scene'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    test('PromptCopyCountsNotifier increments and persists copy count', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(promptCopyCountsProvider);
      await Future<void>.delayed(Duration.zero);

      await container.read(promptCopyCountsProvider.notifier).increment('img_001');
      expect(container.read(promptCopyCountsProvider)['img_001'], 1);

      await container.read(promptCopyCountsProvider.notifier).increment('img_001');
      expect(container.read(promptCopyCountsProvider)['img_001'], 2);

      await container.read(promptCopyCountsProvider.notifier).clear();
      expect(container.read(promptCopyCountsProvider), isEmpty);
    });
  });
}
