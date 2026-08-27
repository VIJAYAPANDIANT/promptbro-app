import 'package:flutter_test/flutter_test.dart';
import 'package:promptbro/data/models/prompt_model.dart';
import 'package:promptbro/data/models/category_model.dart';
import 'package:promptbro/data/models/collection_model.dart';

void main() {
  group('Data Models Unit Tests', () {
    test('PromptModel serialization & deserialization', () {
      final json = {
        'id': 'test_01',
        'title': 'Test Title',
        'description': 'Test Description',
        'category': 'Cinematic',
        'tags': ['test', 'ai'],
        'image': 'https://example.com/img.jpg',
        'likes': 100,
        'copies': 50,
        'prompt': 'A high quality prompt',
      };

      final model = PromptModel.fromJson(json);
      expect(model.id, 'test_01');
      expect(model.title, 'Test Title');
      expect(model.category, 'Cinematic');
      expect(model.tags.length, 2);
      expect(model.likes, 100);
      expect(model.copies, 50);

      final exported = model.toJson();
      expect(exported['id'], 'test_01');
      expect(exported['prompt'], 'A high quality prompt');
    });

    test('CategoryModel deserialization', () {
      final json = {
        'id': 'cat_01',
        'name': 'Cinematic',
        'icon': '🎬',
        'color': '#6366F1',
        'promptCount': 8,
        'description': 'Stunning cinematic images',
      };

      final cat = CategoryModel.fromJson(json);
      expect(cat.id, 'cat_01');
      expect(cat.name, 'Cinematic');
      expect(cat.icon, '🎬');
      expect(cat.color, 0xFF6366F1);
      expect(cat.promptCount, 8);
    });

    test('CollectionModel copyWith and manipulations', () {
      final collection = CollectionModel(
        id: 'col_01',
        name: 'My Board',
        description: 'Board description',
        promptIds: ['p1', 'p2'],
        createdAt: '2026-08-27T00:00:00Z',
        updatedAt: '2026-08-27T00:00:00Z',
      );

      expect(collection.promptIds.length, 2);

      final updated = collection.copyWith(
        name: 'Renamed Board',
        promptIds: [...collection.promptIds, 'p3'],
      );

      expect(updated.name, 'Renamed Board');
      expect(updated.promptIds.length, 3);
      expect(updated.promptIds.contains('p3'), isTrue);
    });
  });
}
