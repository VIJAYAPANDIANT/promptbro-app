import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/local_data_source.dart';
import '../models/prompt_model.dart';
import '../models/category_model.dart';
import '../models/collection_model.dart';
import '../../core/services/hive_service.dart';

final promptRepositoryProvider = Provider<PromptRepository>((ref) {
  return PromptRepository(
    ref.read(localDataSourceProvider),
    ref.read(hiveServiceProvider),
  );
});

class PromptRepository {
  final LocalDataSource _dataSource;
  final HiveService _hiveService;

  PromptRepository(this._dataSource, this._hiveService);

  Future<List<PromptModel>> getAllPrompts() => _dataSource.getPrompts();
  Future<List<CategoryModel>> getCategories() => _dataSource.getCategories();
  Future<List<PromptModel>> getPromptsByCategory(String cat) =>
      _dataSource.getPromptsByCategory(cat);
  Future<PromptModel?> getPromptById(String id) =>
      _dataSource.getPromptById(id);
  Future<List<PromptModel>> searchPrompts(String q) =>
      _dataSource.searchPrompts(q);

  Future<List<PromptModel>> getSavedPrompts() async {
    final ids = _hiveService.getSavedPromptIds();
    return _dataSource.getPromptsByIds(ids);
  }

  Future<List<PromptModel>> getLikedPrompts() async {
    final ids = _hiveService.getLikedPromptIds();
    return _dataSource.getPromptsByIds(ids);
  }

  Future<List<PromptModel>> getRecentlyViewed() async {
    final ids = _hiveService.getRecentlyViewedIds();
    return _dataSource.getPromptsByIds(ids);
  }

  Future<List<PromptModel>> getCollectionPrompts(String collectionId) async {
    final col = _hiveService.getCollection(collectionId);
    if (col == null) return [];
    return _dataSource.getPromptsByIds(col.promptIds);
  }

  void savePrompt(String id) => _hiveService.savePrompt(id);
  void unsavePrompt(String id) => _hiveService.unsavePrompt(id);
  bool isPromptSaved(String id) => _hiveService.isPromptSaved(id);

  void likePrompt(String id) => _hiveService.likePrompt(id);
  void unlikePrompt(String id) => _hiveService.unlikePrompt(id);
  bool isPromptLiked(String id) => _hiveService.isPromptLiked(id);

  Future<void> addRecentlyViewed(String id) => _hiveService.addRecentlyViewed(id);

  List<CollectionModel> getCollections() => _hiveService.getCollections();
  void saveCollection(CollectionModel col) => _hiveService.saveCollection(col);
  void deleteCollection(String id) => _hiveService.deleteCollection(id);
  void addPromptToCollection(String colId, String promptId) =>
      _hiveService.addPromptToCollection(colId, promptId);
  void removePromptFromCollection(String colId, String promptId) =>
      _hiveService.removePromptFromCollection(colId, promptId);

  List<String> getRecentSearches() => _hiveService.getRecentSearches();
  Future<void> addRecentSearch(String q) => _hiveService.addRecentSearch(q);
  void removeRecentSearch(String q) => _hiveService.removeRecentSearch(q);
  void clearRecentSearches() => _hiveService.clearRecentSearches();

  Future<void> clearAllData() => _hiveService.clearAll();
}

/// Reactive saved prompt IDs backed by [HiveService] so every screen stays in sync.
final savedPromptIdsProvider =
    StateNotifierProvider<SavedPromptIdsNotifier, List<String>>((ref) {
  return SavedPromptIdsNotifier(ref.read(hiveServiceProvider));
});

class SavedPromptIdsNotifier extends StateNotifier<List<String>> {
  final HiveService _hiveService;

  SavedPromptIdsNotifier(this._hiveService)
      : super(_hiveService.getSavedPromptIds());

  void toggle(String promptId) {
    if (state.contains(promptId)) {
      _hiveService.unsavePrompt(promptId);
      state = state.where((id) => id != promptId).toList();
    } else {
      _hiveService.savePrompt(promptId);
      state = [promptId, ...state];
    }
  }

  void clear() => state = [];
}

/// Reactive liked prompt IDs backed by [HiveService].
final likedPromptIdsProvider =
    StateNotifierProvider<LikedPromptIdsNotifier, List<String>>((ref) {
  return LikedPromptIdsNotifier(ref.read(hiveServiceProvider));
});

class LikedPromptIdsNotifier extends StateNotifier<List<String>> {
  final HiveService _hiveService;

  LikedPromptIdsNotifier(this._hiveService)
      : super(_hiveService.getLikedPromptIds());

  void toggle(String promptId) {
    if (state.contains(promptId)) {
      _hiveService.unlikePrompt(promptId);
      state = state.where((id) => id != promptId).toList();
    } else {
      _hiveService.likePrompt(promptId);
      state = [promptId, ...state];
    }
  }

  void clear() => state = [];
}

/// Reactive recently viewed prompt IDs backed by [HiveService].
final recentlyViewedIdsProvider =
    StateNotifierProvider<RecentlyViewedIdsNotifier, List<String>>((ref) {
  return RecentlyViewedIdsNotifier(ref.read(hiveServiceProvider));
});

class RecentlyViewedIdsNotifier extends StateNotifier<List<String>> {
  final HiveService _hiveService;

  RecentlyViewedIdsNotifier(this._hiveService)
      : super(_hiveService.getRecentlyViewedIds());

  Future<void> record(String promptId) async {
    final updated = [promptId, ...state.where((id) => id != promptId)];
    state = updated.length > 20 ? updated.sublist(0, 20) : updated;
    await _hiveService.addRecentlyViewed(promptId);
  }

  void clear() => state = [];
}
