import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/prompt_model.dart';
import '../models/category_model.dart';
import '../../core/constants/app_constants.dart';

final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSource();
});

class LocalDataSource {
  List<PromptModel>? _promptsCache;
  List<CategoryModel>? _categoriesCache;

  Future<List<PromptModel>> getPrompts() async {
    if (_promptsCache != null) return _promptsCache!;
    final jsonStr = await rootBundle.loadString(AppConstants.promptsDataPath);
    final List<dynamic> jsonList = json.decode(jsonStr) as List;
    _promptsCache = jsonList
        .map((e) => PromptModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return _promptsCache!;
  }

  Future<List<CategoryModel>> getCategories() async {
    if (_categoriesCache != null) return _categoriesCache!;
    final jsonStr = await rootBundle.loadString(AppConstants.categoriesDataPath);
    final List<dynamic> jsonList = json.decode(jsonStr) as List;
    _categoriesCache = jsonList
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return _categoriesCache!;
  }

  Future<List<PromptModel>> getPromptsByCategory(String category) async {
    final all = await getPrompts();
    return all.where((p) => p.category == category).toList();
  }

  Future<PromptModel?> getPromptById(String id) async {
    final all = await getPrompts();
    try {
      return all.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<PromptModel>> searchPrompts(String query) async {
    if (query.trim().isEmpty) return [];
    final all = await getPrompts();
    final q = query.toLowerCase();
    return all.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.tags.any((tag) => tag.toLowerCase().contains(q)) ||
          p.description.toLowerCase().contains(q);
    }).toList();
  }

  Future<List<PromptModel>> getPromptsByIds(List<String> ids) async {
    final all = await getPrompts();
    final byId = {for (final prompt in all) prompt.id: prompt};
    return ids.map((id) => byId[id]).whereType<PromptModel>().toList();
  }
}
