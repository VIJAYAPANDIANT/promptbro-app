import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/hive_constants.dart';
import '../../data/models/collection_model.dart';

final hiveServiceProvider = Provider<HiveService>((ref) => HiveService());

class HiveService {
  // Saved Prompts
  Box<String> get _savedBox => Hive.box<String>(HiveConstants.savedPromptsBox);
  Box<String> get _likedBox => Hive.box<String>(HiveConstants.likedPromptsBox);
  Box<CollectionModel> get _collectionsBox =>
      Hive.box<CollectionModel>(HiveConstants.collectionsBox);
  Box<String> get _recentSearchesBox =>
      Hive.box<String>(HiveConstants.recentSearchesBox);
  Box<String> get _recentlyViewedBox =>
      Hive.box<String>(HiveConstants.recentlyViewedBox);

  // --- Saved Prompts ---
  void savePrompt(String promptId) => _savedBox.put(promptId, promptId);
  void unsavePrompt(String promptId) => _savedBox.delete(promptId);
  bool isPromptSaved(String promptId) => _savedBox.containsKey(promptId);
  List<String> getSavedPromptIds() => _savedBox.values.toList();

  // --- Liked Prompts ---
  void likePrompt(String promptId) => _likedBox.put(promptId, promptId);
  void unlikePrompt(String promptId) => _likedBox.delete(promptId);
  bool isPromptLiked(String promptId) => _likedBox.containsKey(promptId);
  List<String> getLikedPromptIds() => _likedBox.values.toList();

  // --- Collections ---
  void saveCollection(CollectionModel collection) =>
      _collectionsBox.put(collection.id, collection);
  void deleteCollection(String id) => _collectionsBox.delete(id);
  List<CollectionModel> getCollections() => _collectionsBox.values.toList();
  CollectionModel? getCollection(String id) => _collectionsBox.get(id);

  void addPromptToCollection(String collectionId, String promptId) {
    final col = _collectionsBox.get(collectionId);
    if (col != null) {
      final updated = col.copyWith(
        promptIds: [...col.promptIds, promptId],
        updatedAt: DateTime.now().toIso8601String(),
      );
      _collectionsBox.put(collectionId, updated);
    }
  }

  void removePromptFromCollection(String collectionId, String promptId) {
    final col = _collectionsBox.get(collectionId);
    if (col != null) {
      final updated = col.copyWith(
        promptIds: col.promptIds.where((id) => id != promptId).toList(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      _collectionsBox.put(collectionId, updated);
    }
  }

  // --- Recent Searches ---
  Future<void> addRecentSearch(String query) async {
    if (query.trim().isEmpty) return;
    final existing = _recentSearchesBox.values.toList();
    existing.remove(query);
    if (existing.length >= 10) existing.removeLast();
    await _recentSearchesBox.clear();
    await _recentSearchesBox.put(query, query);
    for (final s in existing) {
      await _recentSearchesBox.put(s, s);
    }
  }

  void removeRecentSearch(String query) => _recentSearchesBox.delete(query);
  void clearRecentSearches() => _recentSearchesBox.clear();
  List<String> getRecentSearches() => _recentSearchesBox.values.toList();

  // --- Recently Viewed ---
  Future<void> addRecentlyViewed(String promptId) async {
    final existing = _recentlyViewedBox.values.toList();
    existing.remove(promptId);
    if (existing.length >= 20) existing.removeLast();
    await _recentlyViewedBox.clear();
    await _recentlyViewedBox.put(promptId, promptId);
    for (final id in existing) {
      await _recentlyViewedBox.put(id, id);
    }
  }

  List<String> getRecentlyViewedIds() => _recentlyViewedBox.values.toList();

  // --- Clear All ---
  Future<void> clearAll() async {
    await _savedBox.clear();
    await _likedBox.clear();
    await _collectionsBox.clear();
    await _recentSearchesBox.clear();
    await _recentlyViewedBox.clear();
  }
}
