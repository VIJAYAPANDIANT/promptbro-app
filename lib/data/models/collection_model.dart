import 'package:hive/hive.dart';

part 'collection_model.g.dart';

@HiveType(typeId: 0)
class CollectionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  List<String> promptIds;

  @HiveField(4)
  final String createdAt;

  @HiveField(5)
  String updatedAt;

  @HiveField(6)
  String? coverImage;

  CollectionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.promptIds,
    required this.createdAt,
    required this.updatedAt,
    this.coverImage,
  });

  CollectionModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? promptIds,
    String? createdAt,
    String? updatedAt,
    String? coverImage,
    bool clearCoverImage = false,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      promptIds: promptIds ?? this.promptIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      coverImage: clearCoverImage ? null : (coverImage ?? this.coverImage),
    );
  }
}
